import Testing
import Foundation
@testable import NetworkSDK

@Suite("NetworkSDK Consolidated Tests", .serialized)
struct AllTests {
    
    init() {
        MockURLProtocol.requestHandler = nil
        MockURLProtocol.callCount = 0
    }
    
    // MARK: - NetworkClient Tests
    
    @Test("Successful request decoding")
    func testSuccess() async throws {
        let (client, _) = try makeSUT()
        let successData = "{\"id\": \"1\", \"username\": \"test\"}".data(using: .utf8)!
        MockURLProtocol.requestHandler = { _ in
            (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!, successData)
        }
        struct MockUser: Decodable { let id: String; let username: String }
        let result: MockUser = try await client.request(MockEndpoint())
        #expect(result.id == "1")
        #expect(result.username == "test")
    }
    
    @Test("Retry succeeds on second attempt")
    func testRetrySuccess() async throws {
        let retryConfig = RetryConfig(maxRetries: 2, retryDelay: 0.01, exponentialBackoff: false)
        let (client, _) = try makeSUT(retryConfig: retryConfig)
        MockURLProtocol.requestHandler = { _ in
            let count = MockURLProtocol.callCount
            MockURLProtocol.callCount += 1
            if count == 0 {
                return (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 500, httpVersion: nil, headerFields: nil)!, Data())
            } else {
                return (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!, "{\"ok\": true}".data(using: .utf8)!)
            }
        }
        struct MockResponse: Decodable { let ok: Bool }
        let result: MockResponse = try await client.request(MockEndpoint())
        #expect(result.ok == true)
        #expect(MockURLProtocol.callCount == 2)
    }
    
    @Test("Token Refresh: Success when Remember Me enabled")
    func testRefreshSuccess() async throws {
        nonisolated(unsafe) var refreshCalled = false
        let client = NetworkClient(
            baseURL: URL(string: "https://api.example.com")!,
            session: makeSession(),
            retryConfig: RetryConfig(maxRetries: 1, retryDelay: 0.01),
            refreshHandler: { 
                refreshCalled = true
                return "new_token" 
            },
            isRememberMeEnabled: { true }
        )
        MockURLProtocol.requestHandler = { _ in
            let count = MockURLProtocol.callCount
            MockURLProtocol.callCount += 1
            if count == 0 {
                return (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 401, httpVersion: nil, headerFields: nil)!, Data())
            } else {
                return (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!, "{\"ok\": true}".data(using: .utf8)!)
            }
        }
        struct MockResponse: Decodable { let ok: Bool }
        let result: MockResponse = try await client.request(MockEndpoint())
        #expect(result.ok == true)
        #expect(refreshCalled == true)
        #expect(MockURLProtocol.callCount == 2)
    }
    
    @Test("Token Refresh: Logout when Remember Me disabled")
    func testNoRefreshWhenRememberMeDisabled() async throws {
        nonisolated(unsafe) var logoutCalled = false
        nonisolated(unsafe) var refreshCalled = false
        let client = NetworkClient(
            baseURL: URL(string: "https://api.example.com")!,
            session: makeSession(),
            refreshHandler: { 
                refreshCalled = true
                return "new_token" 
            },
            isRememberMeEnabled: { false }
        )
        client.onUnauthorized = { logoutCalled = true }
        MockURLProtocol.requestHandler = { _ in
            MockURLProtocol.callCount += 1
            return (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 401, httpVersion: nil, headerFields: nil)!, Data())
        }
        do {
            struct MockResponse: Decodable { let ok: Bool }
            _ = try await client.request(MockEndpoint()) as MockResponse
        } catch {
            #expect(logoutCalled == true)
            #expect(refreshCalled == false)
            #expect(MockURLProtocol.callCount == 1)
        }
    }
    
    // MARK: - SDK Repository Tests
    
    @Test("AuthRepository login success")
    func testAuthLoginSuccess() async throws {
        let mockClient = MockNetworkClient()
        let authRepo = AuthRepository(client: mockClient)
        let response = try await authRepo.login(userName: "john_doe", password: "password123")
        #expect(response.accessToken == "mock_token")
    }

    @Test("Error Parsing: Fails when response is malformed")
    func testDecodingError() async throws {
        let (client, _) = try makeSUT()
        MockURLProtocol.requestHandler = { _ in
            (HTTPURLResponse(url: URL(string: "https://a.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!, "invalid_json".data(using: .utf8)!)
        }
        do {
            struct MockResponse: Decodable { let ok: Bool }
            _ = try await client.request(MockEndpoint()) as MockResponse
            Issue.record("Should have failed with decoding error")
        } catch {
            // Success: caught the decoding error
        }
    }

    // MARK: - Helpers
    
    func makeSUT(interceptors: [any RequestInterceptor] = [], 
                 retryConfig: RetryConfig = RetryConfig()) throws -> (NetworkClient, URLSession) {
        let session = makeSession()
        let client = NetworkClient(baseURL: URL(string: "https://api.example.com")!, 
                                   session: session, 
                                   interceptors: interceptors, 
                                   retryConfig: retryConfig)
        return (client, session)
    }
    
    func makeSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }
}

private final class MockNetworkClient: @unchecked Sendable, NetworkClientProtocol {
    var onUnauthorized: (@Sendable () -> Void)?
    func request<T>(_ endpoint: Endpoint) async throws -> T where T : Decodable {
        if let authEndpoint = endpoint as? AuthEndpoint {
            switch authEndpoint {
            case .login: return AuthResponse(accessToken: "mock_token", userId: "uid_1") as! T
            case .refreshToken: return AuthResponse(accessToken: "refreshed_token", userId: "uid_1") as! T
            }
        }
        if let messageEndpoint = endpoint as? MessageEndpoint {
            switch messageEndpoint {
            case .fetchMessages:
                return [Message(id: "1", to: "me", isSender: false, message: "Test", timestamp: ISO8601DateFormatter().string(from: Date()))] as! T
            case .sendMessage(let request):
                return Message(id: "msg_sent", to: request.to, isSender: true, message: request.message, timestamp: ISO8601DateFormatter().string(from: Date())) as! T
            }
        }
        throw SDKError.unknown
    }
    func requestVoid(_ endpoint: Endpoint) async throws {}
}
