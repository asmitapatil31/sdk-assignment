import Foundation

/// Protocol defining messaging-related operations.
public protocol MessageRepositoryProtocol: Sendable {
    /// Sends a message to a specific recipient.
    /// - Parameters:
    ///   - to: The unique identifier of the recipient.
    ///   - message: The text content of the message.
    ///   - attachmentUrl: An optional URL for attached media.
    /// - Returns: A `Message` object representing the sent message.
    func sendMessage(to: String, message: String, attachmentUrl: String?) async throws -> Message
    
    /// Fetches a list of messages for a specific user.
    /// - Parameter userId: The unique identifier of the user whose messages should be fetched.
    /// - Returns: An optional array of `Message` objects.
    func fetchMessages(userId: String) async throws -> [Message]?
}
