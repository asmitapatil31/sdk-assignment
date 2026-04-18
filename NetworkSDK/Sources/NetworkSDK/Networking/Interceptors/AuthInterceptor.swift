import Foundation

public final class AuthInterceptor: RequestInterceptor, Sendable {
    private let tokenProvider: @Sendable () async -> String?
    
    public init(tokenProvider: @escaping @Sendable () async -> String?) {
        self.tokenProvider = tokenProvider
    }
    
    public func adapt(_ request: URLRequest) async throws -> URLRequest {
        var adapted = request
        if let token = await tokenProvider() {
            adapted.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return adapted
    }
}
