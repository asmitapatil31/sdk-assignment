import Foundation

/// Data model for sending a new message.
public struct SendMessageRequest: Codable, Sendable {
    /// The unique identifier of the recipient.
    public let to: String
    
    /// The text content of the message to be sent.
    public let message: String
    
    /// An optional URL for an attached file or image.
    public let attachmentUrl: String?
    
    /// Initializes a new SendMessageRequest.
    public init(to: String, message: String, attachmentUrl: String? = nil) {
        self.to = to
        self.message = message
        self.attachmentUrl = attachmentUrl
    }
    
    enum CodingKeys: String, CodingKey {
        case to, message
        case attachmentUrl = "attachment_url"
    }
}
