import Foundation

/// Represents a single message in a conversation.
public struct Message: Codable, Identifiable, Sendable {
    /// Unique identifier for the message.
    public let id: String
    
    /// The intended recipient of the message.
    public let to: String
    
    /// Indicates whether the current user is the sender of this message.
    public let isSender: Bool
    
    /// The text content of the message.
    public let message: String
    
    /// Optional URL for any files attached to the message.
    public let attachmentUrl: String?
    
    /// The time at which the message was sent (ISO 8601 format).
    public let timestamp: String?
    
    /// Initializes a new Message object.
    public init(id: String, to: String, isSender: Bool, message: String, attachmentUrl: String? = nil, timestamp: String? = nil) {
        self.id = id
        self.to = to
        self.isSender = isSender
        self.message = message
        self.attachmentUrl = attachmentUrl
        self.timestamp = timestamp
    }
    
    enum CodingKeys: String, CodingKey {
        case id, to, isSender, message
        case attachmentUrl = "attachment_url"
        case timestamp
    }
}
