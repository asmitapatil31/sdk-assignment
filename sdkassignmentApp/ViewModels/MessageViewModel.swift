import SwiftUI
import NetworkSDK

@MainActor @Observable
class MessageViewModel {
    var messages: [Message] = []
    var newMessage: String = ""
    var isLoading: Bool = false
    
    private let messageProtocol: any MessageRepositoryProtocol
    private let recipientId: String
    
    init(messageProtocol: any MessageRepositoryProtocol, recipientId: String) {
        self.messageProtocol = messageProtocol
        self.recipientId = recipientId
    }
    
    func fetchMessages() async {
        isLoading = true
        do {
            if let fetched = try await messageProtocol.fetchMessages(userId: AuthManager.shared.userId ?? "unknown") {
                messages = fetched
            }
        } catch {
            error.localizedDescription.showAlert()
        }
        isLoading = false
    }
    
    func sendMessage() async {
        let messageText = newMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !messageText.isEmpty else { return }
        
        newMessage = "" // Clear input
        
        do {
            let sentMessage = try await messageProtocol.sendMessage(to: recipientId, message: messageText, attachmentUrl: nil)
            messages.append(sentMessage)
        } catch {
            error.localizedDescription.showAlert()
            newMessage = messageText // Restore text on failure
        }
    }
}
