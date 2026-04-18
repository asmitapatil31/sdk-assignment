import Foundation

public final class MessageRepository: MessageRepositoryProtocol, Sendable {
    private let client: any NetworkClientProtocol
    
    public init(client: any NetworkClientProtocol) {
        self.client = client
    }
    
    public func sendMessage(to: String, message: String, attachmentUrl: String?) async throws -> Message {
        try await client.request(MessageEndpoint.sendMessage(SendMessageRequest(to: to, message: message, attachmentUrl: attachmentUrl)))
    }
    
    public func fetchMessages(userId: String) async throws -> [Message]? {
        try await client.request(MessageEndpoint.fetchMessages(userId: userId))
    }
}
