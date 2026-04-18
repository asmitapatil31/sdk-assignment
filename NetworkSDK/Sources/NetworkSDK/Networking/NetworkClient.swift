//
//  NetworkClient.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 16/04/26.
//

import Foundation

public final class NetworkClient: @unchecked Sendable, NetworkClientProtocol {
    
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let interceptors: [any RequestInterceptor]
    private let retryConfig: RetryConfig
    
    public var onUnauthorized: (@Sendable () -> Void)?
    public var refreshHandler: (@Sendable () async throws -> String?)?
    public var isRememberMeEnabled: @Sendable () -> Bool
    private let tokenExpiry: TimeInterval
    
    public init(baseURL: URL,
                session: URLSession = .shared,
                decoder: JSONDecoder = .default,
                interceptors: [any RequestInterceptor] = [],
                retryConfig: RetryConfig = RetryConfig(),
                onUnauthorized: (@Sendable () -> Void)? = nil,
                refreshHandler: (@Sendable () async throws -> String?)? = nil,
                isRememberMeEnabled: @escaping @Sendable () -> Bool = { false },
                tokenExpiry: TimeInterval = 3600) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
        self.interceptors = interceptors
        self.retryConfig = retryConfig
        self.onUnauthorized = onUnauthorized
        self.refreshHandler = refreshHandler
        self.isRememberMeEnabled = isRememberMeEnabled
        self.tokenExpiry = tokenExpiry
    }
    
    public func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        var lastError: Error?
        
        for attempt in 0...retryConfig.maxRetries {
            do {
                let urlRequest = try await buildRequest(from: endpoint)
                let data: Data
                do {
                    // Try our internal mock handler first
                    data = try await performMockRequest(for: endpoint, request: urlRequest)
                } catch SDKError.unknown {
                    // Fallback to real networking if mock handler doesn't handle this path
                    let (networkData, response) = try await session.data(for: urlRequest)
                    try validate(response: response, data: networkData)
                    data = networkData
                }
                
                // Intercept success
                for interceptor in interceptors {
                    await interceptor.intercept(response: HTTPURLResponse(url: urlRequest.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, data: data, error: nil)
                }
                return try decoder.decode(T.self, from: data)
            } catch {
                lastError = error
                
                let isAuthRequest = endpoint.path.contains("/auth/login") || endpoint.path.contains("/auth/refresh")
                
                if case SDKError.unauthorized = error, !isAuthRequest, isRememberMeEnabled() {
                    do {
                        if let _ = try await refreshHandler?() {
                            continue
                        }
                    } catch {
                        onUnauthorized?()
                        throw error
                    }
                } else if case SDKError.sessionExpired = error, !isAuthRequest, isRememberMeEnabled() {
                    do {
                        if let _ = try await refreshHandler?() {
                            continue
                        }
                    } catch {
                        onUnauthorized?()
                        throw error
                    }
                } else if case SDKError.unauthorized = error {
                    onUnauthorized?()
                    throw error
                } else if case SDKError.sessionExpired = error {
                    onUnauthorized?()
                    throw error
                }
                
                // NEW: Intercept error
                for interceptor in interceptors {
                    await interceptor.intercept(response: HTTPURLResponse(url: URL(string: "about:blank")!, statusCode: 0, httpVersion: nil, headerFields: nil)!, data: nil, error: error)
                }
                
                guard shouldRetry(error: error, attempt: attempt) else {
                    throw error
                }
                try await performRetryDelay(for: attempt)
            }
        }
        
        throw lastError ?? SDKError.unknown
    }
    
    public func requestVoid(_ endpoint: Endpoint) async throws {
        var lastError: Error?
        
        for attempt in 0...retryConfig.maxRetries {
            do {
                let urlRequest = try await buildRequest(from: endpoint)
                do {
                    _ = try await performMockRequest(for: endpoint, request: urlRequest)
                } catch SDKError.unknown {
                    let (networkData, response) = try await session.data(for: urlRequest)
                    try validate(response: response, data: networkData)
                }
                return
            } catch {
                lastError = error
                
                let isAuthRequest = endpoint.path.contains("/auth/login") || endpoint.path.contains("/auth/refresh")
                
                if case SDKError.unauthorized = error, !isAuthRequest, isRememberMeEnabled() {
                    do {
                        if let _ = try await refreshHandler?() {
                            continue
                        }
                    } catch {
                        onUnauthorized?()
                        throw error
                    }
                } else if case SDKError.sessionExpired = error, !isAuthRequest, isRememberMeEnabled() {
                    do {
                        if let _ = try await refreshHandler?() {
                            continue
                        }
                    } catch {
                        onUnauthorized?()
                        throw error
                    }
                } else if case SDKError.unauthorized = error {
                    onUnauthorized?()
                    throw error
                } else if case SDKError.sessionExpired = error {
                    onUnauthorized?()
                    throw error
                }
                
                guard shouldRetry(error: error, attempt: attempt) else {
                    throw error
                }
                try await performRetryDelay(for: attempt)
            }
        }
        
        throw lastError ?? SDKError.unknown
    }
    
    // MARK: - Mock Logic
    
    private func performMockRequest(for endpoint: Endpoint, request: URLRequest) async throws -> Data {
        // 1. Route based on path
        if endpoint.path.contains("/auth/login") {
            return try handleLogin(endpoint: endpoint)
        } else if endpoint.path.contains("/auth/refresh") {
            return try handleRefresh(request: request)
        } else if endpoint.path.contains("/messages/send") {
            try validateToken(in: request)
            return try handleSendMessage(endpoint: endpoint)
        } else if endpoint.path.contains("/messages") {
            try validateToken(in: request)
            let data: [Message] = try JSONLoader.load("messages")
            return try JSONEncoder().encode(data)
        }
        
        throw SDKError.unknown
    }
    
    private func validateToken(in request: URLRequest) throws {
        guard let authHeader = request.value(forHTTPHeaderField: "Authorization"),
              authHeader.hasPrefix("Bearer ") else {
            throw SDKError.unauthorized
        }
        
        let encodedToken = String(authHeader.dropFirst(7))
        guard let decodedData = Data(base64Encoded: encodedToken),
              let token = String(data: decodedData, encoding: .utf8) else {
            throw SDKError.unauthorized
        }
        
        let components = token.components(separatedBy: ".")
        
        guard components.count == 2,
              let expiryTimestamp = Double(components[1]) else {
            throw SDKError.unauthorized
        }
        
        let now = Date().timeIntervalSince1970
        if expiryTimestamp < now {
            throw SDKError.sessionExpired
        }
    }
    
    private func handleLogin(endpoint: Endpoint) throws -> Data {
        guard let loginData = endpoint.body as? LoginRequest else {
            throw SDKError.unknown
        }
        
        let users: [User] = try JSONLoader.load("users")
        if let user = users.first(where: { $0.username == loginData.username && $0.password == loginData.password }) {
            let expiry = Date().timeIntervalSince1970 + tokenExpiry
            let plainToken = "\(user.username).\(Int(expiry))"
            let token = plainToken.data(using: .utf8)?.base64EncodedString() ?? plainToken
            let response = [
                "access_token": token,
                "user_id": user.id
            ]
            return try JSONSerialization.data(withJSONObject: response)
        } else {
            throw SDKError.unauthorized
        }
    }
    
    private func handleRefresh(request: URLRequest) throws -> Data {
        // Extract existing username from expired token
        guard let authHeader = request.value(forHTTPHeaderField: "Authorization") else {
            throw SDKError.unauthorized
        }
        
        let encodedToken = String(authHeader.dropFirst(7))
        let decodedData = Data(base64Encoded: encodedToken)
        let token = decodedData.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        let components = token.components(separatedBy: ".")
        let username = components.first ?? "unknown"
        
        // Issue new token
        let expiry = Date().timeIntervalSince1970 + tokenExpiry
        let plainToken = "\(username).\(Int(expiry))"
        let newToken = plainToken.data(using: .utf8)?.base64EncodedString() ?? plainToken
        let response = [
            "access_token": newToken,
            "user_id": "mock_id"
        ]
        return try JSONSerialization.data(withJSONObject: response)
    }
    
    private func handleSendMessage(endpoint: Endpoint) throws -> Data {
        guard let sendRequest = endpoint.body as? SendMessageRequest else {
            throw SDKError.unknown
        }
        
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let message = Message(id: UUID().uuidString,
                              to: sendRequest.to,
                              isSender: true,
                              message: sendRequest.message,
                              attachmentUrl: sendRequest.attachmentUrl,
                              timestamp: timestamp)
        return try JSONEncoder.default.encode(message)
    }
    
    private func buildRequest(from endpoint: Endpoint) async throws -> URLRequest {
        var components = URLComponents(url: self.baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false)
        components?.queryItems = endpoint.queryItems
        
        guard let url = components?.url else {
            throw SDKError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        endpoint.headers?.forEach {
            request.setValue($1, forHTTPHeaderField: $0)
        }
        
        if let body = endpoint.body {
            request.httpBody = try JSONEncoder.default.encode(AnyEncodable(body))
        }
        
        var adapted = request
        for interceptor in interceptors {
            adapted = try await interceptor.adapt(adapted)
        }
        
        return adapted
    }
    
    private func validate(response: URLResponse, data: Data?) throws {
        guard let http = response as? HTTPURLResponse else {
            throw SDKError.invalidResponse
        }
        
        switch http.statusCode {
        case 200...299: break
        case 401:       throw SDKError.unauthorized
        case 408:       throw SDKError.statusCode(408, data) // Request Timeout
        case 500...599: throw SDKError.serverError(http.statusCode)
        default:        throw SDKError.statusCode(http.statusCode, data)
        }
    }
    
    private func shouldRetry(error: Error, attempt: Int) -> Bool {
        guard attempt < retryConfig.maxRetries else { return false }
        
        if let networkError = error as? SDKError {
            switch networkError {
            case .serverError(let code):
                return (500...599).contains(code) || code == 408
            case .statusCode(let code, _):
                return code == 408 || (500...599).contains(code)
            case .networkError(let underlying):
                return isRetryableURLError(underlying)
            case .noInternetConnection:
                return true
            default:
                return false
            }
        }
        
        return isRetryableURLError(error)
    }
    
    private func isRetryableURLError(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorTimedOut,
                NSURLErrorCannotConnectToHost,
                NSURLErrorNetworkConnectionLost,
                NSURLErrorDNSLookupFailed,
                NSURLErrorResourceUnavailable,
            NSURLErrorNotConnectedToInternet:
                return true
            default:
                return false
            }
        }
        return false
    }
    
    private func performRetryDelay(for attempt: Int) async throws {
        let delay: TimeInterval
        if retryConfig.exponentialBackoff {
            delay = retryConfig.retryDelay * pow(2.0, Double(attempt))
        } else {
            delay = retryConfig.retryDelay
        }
        
        try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
    }
}

public extension JSONDecoder {
    static var `default` : JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

public extension JSONEncoder {
    static var `default` : JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    
    init<T: Encodable>(_ wrapped: T) {
        _encode = wrapped.encode
    }
    
    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
