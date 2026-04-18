import Foundation

public protocol TokenStoreProtocol: Sendable {
    func saveToken(_ token: String)
    func getToken() -> String?
    func deleteToken()
}

public final class InMemoryTokenStore: TokenStoreProtocol, @unchecked Sendable {
    private let lock = NSLock()
    private var token: String?
    
    public init() {}
    
    public func saveToken(_ token: String) {
        lock.lock()
        defer { lock.unlock() }
        self.token = token
    }
    
    public func getToken() -> String? {
        lock.lock()
        defer { lock.unlock() }
        return token
    }
    
    public func deleteToken() {
        lock.lock()
        defer { lock.unlock() }
        token = nil
    }
}
