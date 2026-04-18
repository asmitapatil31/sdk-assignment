import SwiftUI
import NetworkSDK

struct MessageView: View {
    @Binding var isLoggedIn: Bool
    @Environment(\.networkSDK) var networkSDK
    @State private var viewModel: MessageViewModel?
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let vm = viewModel {
                    messageList(vm)
                    senderView(vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Logout") {
                        AuthManager.shared.clearAuth()
                        withAnimation {
                            isLoggedIn = false
                        }
                    }
                }
            }
            .task {
                if let messageRepository = networkSDK?.messageRepository {
                    let vm = MessageViewModel(messageProtocol: messageRepository, recipientId: "divaj_rout")
                    self.viewModel = vm
                    await vm.fetchMessages()
                }
            }
        }
    }
    
    private func messageList(_ vm: MessageViewModel) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(vm.messages) { message in
                        MessageBubble(message: message, isCurrentUser: message.isSender)
                    }
                }
                .padding(16)
            }
            .onChange(of: vm.messages.count) {
                if let lastId = vm.messages.last?.id {
                    withAnimation {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    private func senderView(_ vm: MessageViewModel) -> some View {
        @Bindable var vm = vm
        return VStack(spacing: 0) {
            Divider()
            HStack(alignment: .bottom, spacing: 12) {
                TextField("Type a message...", text: $vm.newMessage, axis: .vertical)
                    .Mulish(size: 16)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.appBackground)
                    .clipShape(type: .roundedRect(20))
                    .focused($isInputFocused)
                    .lineLimit(1...5)
                
                Button {
                    Task {
                        await vm.sendMessage()
                    }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .Mulish(size: 20)
                        .foregroundColor(.appBlue)
                        .padding(8)
                }
                .disabled(vm.newMessage.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(vm.newMessage.trimmingCharacters(in: .whitespaces).isEmpty ? 0.3 : 1.0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.appWhite)
        }
    }
}

struct MessageBubble: View {
    let message: Message
    let isCurrentUser: Bool
    
    var body: some View {
        HStack {
            if isCurrentUser { Spacer(minLength: 64) }
            
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.message)
                    .Mulish(size: 16)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isCurrentUser ? .appBlue : .appBackground)
                    .foregroundColor(isCurrentUser ? .white : .dark)
                    .clipShape(type: isCurrentUser ? .custom(16, [.topLeft, .topRight, .bottomLeft]) : .custom(16, [.topLeft, .topRight, .bottomRight]))
                
                if let date = message.timestamp?.toDate() {
                    Text(date, format: .dateTime.hour().minute())
                        .Mulish(size: 13)
                        .foregroundColor(.dark200)
                }
            }
            
            if !isCurrentUser { Spacer(minLength: 64) }
        }
    }
    
}


#Preview {
    MessageView(isLoggedIn: .constant(true))
}
