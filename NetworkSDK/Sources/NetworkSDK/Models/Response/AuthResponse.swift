import Foundation

/// Response received after a successful authentication request.
public struct AuthResponse: Codable, Sendable {
    /// The access token to be used for subsequent authenticated requests.
    public let accessToken: String
    
    /// The unique identifier of the authenticated user.
    public let userId: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case userId = "user_id"
    }
}
