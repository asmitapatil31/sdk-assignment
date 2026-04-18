import Foundation

/// The primary entry point for the NetworkSDK.
/// Use this class to access authentication and messaging repositories.
public final class NetworkSDK: Sendable, NetworkSDKProtocol {
    /// Repository for authentication-related operations like login and logout.
    public let authRepository: any AuthRepositoryProtocol
    
    /// Repository for messaging-related operations like sending and fetching messages.
    public let messageRepository: any MessageRepositoryProtocol
    
    /// Initializes the SDK with the provided configuration.
    /// - Parameter configuration: The SDKConfiguration containing baseURL and token provider.
    public init(configuration: SDKConfiguration) {
        let client = NetworkClient(baseURL: configuration.baseURL,
                                   session: .shared,
                                   decoder: .default,
                                   interceptors: [ LoggingInterceptor(),
                                                   AuthInterceptor { await configuration.tokenProvider() }],
                                   isRememberMeEnabled: { configuration.isRememberMeEnabled() },
                                   tokenExpiry: configuration.tokenExpiry)
        
        let authRepo = AuthRepository(client: client)
        let messageRepo = MessageRepository(client: client)
        
        self.authRepository = authRepo
        self.messageRepository = messageRepo
        
        // Connect the circular dependency for automatic token refresh
        client.refreshHandler = { [weak authRepo] in
            let response = try await authRepo?.refreshToken()
            if let response {
                // Notify the application to persist the new token
                configuration.onTokenRefreshed?(response)
                return response.accessToken
            }
            return nil
        }
        
        // Pass through the unauthorized callback
        client.onUnauthorized = configuration.onUnauthorized
    }
}
