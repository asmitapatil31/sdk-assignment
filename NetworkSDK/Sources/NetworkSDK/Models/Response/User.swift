import Foundation

/// Represents a user profile
public struct User: Codable, Identifiable, Sendable {
    public let id: String
    public let username: String
    public let fullName: String?
    public let avatarURL: String?
    public let password: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case username
        case fullName = "full_name"
        case avatarURL = "avatar_url"
        case password
    }
}
