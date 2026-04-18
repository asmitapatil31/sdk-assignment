import Foundation

public final class AuthRepository: AuthRepositoryProtocol, Sendable {
    private let client: any NetworkClientProtocol
    
    public init(client: any NetworkClientProtocol) {
        self.client = client
    }
    
    public func login(userName: String, password: String) async throws -> AuthResponse {
        try await client.request(AuthEndpoint.login(LoginRequest(username: userName, password: password)))
    }
    
    public func logout() {
        // Handled by AuthManager clearing the Keychain token
    }
    
    public func refreshToken() async throws -> AuthResponse {
        try await client.request(AuthEndpoint.refreshToken)
    }
}
