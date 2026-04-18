import Foundation
import NetworkSDK

@MainActor
class AuthManager {
    static let shared = AuthManager()
    
    private(set) var accessToken: String? {
        get { KeychainManager.get(for: "access_token") }
        set {
            if let newValue {
                try? KeychainManager.save(newValue, for: "access_token")
            } else {
                KeychainManager.delete(for: "access_token")
            }
        }
    }
    
    private(set) var userId: String? {
        get { KeychainManager.get(for: "user_id") }
        set {
            if let newValue {
                try? KeychainManager.save(newValue, for: "user_id")
            } else {
                KeychainManager.delete(for: "user_id")
            }
        }
    }
    
    func saveAuth(token: String, userId: String) {
        self.accessToken = token
        self.userId = userId
    }
    
    func clearAuth() {
        accessToken = nil
        userId = nil
    }
}

extension Notification.Name {
    static let sessionExpired = Notification.Name("sessionExpired")
}
