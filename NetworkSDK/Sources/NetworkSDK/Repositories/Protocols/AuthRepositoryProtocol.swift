import Foundation

/// Protocol defining authentication-related operations.
public protocol AuthRepositoryProtocol: Sendable {
    /// Performs a login request with the provided credentials.
    /// - Parameters:
    ///   - userName: The user's account name.
    ///   - password: The user's password.
    /// - Returns: An `AuthResponse` containing token and user information.
    func login(userName: String, password: String) async throws -> AuthResponse
    
    /// Clears the current authentication state.
    func logout()
    
    /// Requests a new access token using the internal refresh logic.
    /// - Returns: A new `AuthResponse` if successful.
    func refreshToken() async throws -> AuthResponse
}
