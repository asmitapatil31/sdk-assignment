import Foundation

/// Data model for a login request.
public struct LoginRequest: Codable, Sendable {
    /// The account username provided by the user.
    public let username: String
    
    /// The account password provided by the user.
    public let password: String
    
    /// Initializes a new LoginRequest.
    public init(username: String, password: String) {
        self.username = username
        self.password = password
    }
}
