//
//  SDKConfiguration.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 17/04/26.
//
import Foundation

/// Configuration object used to initialize the NetworkSDK.
public struct SDKConfiguration: Sendable {
    /// The base URL for all API requests.
    public let baseURL: URL
    
    /// A closure that provides the current authentication token.
    /// This is used by the SDK to inject Bearer tokens into requests.
    public let tokenProvider: @Sendable () async -> String?
    
    /// Whether "Remember Me" functionality is enabled for automatic token refresh.
    public let isRememberMeEnabled: @Sendable () -> Bool
    
    /// A callback triggered when a request fails due to unauthorized access (401)
    /// and cannot be refreshed automatically.
    public let onUnauthorized: (@Sendable () -> Void)?
    
    /// A callback triggered when an automatic token refresh succeeds.
    /// Use this to persist the updated token and user information.
    public let onTokenRefreshed: (@Sendable (AuthResponse) -> Void)?
    
    /// The duration in seconds after which a token should expire.
    /// Default is 3600 seconds (1 hour).
    public let tokenExpiry: TimeInterval
    
    /// Initializes the configuration.
    /// - Parameters:
    ///   - baseURL: The server's base API URL.
    ///   - isRememberMeEnabled: Enable or disable automatic sessions. Defaults to false.
    ///   - tokenProvider: A closure returning the current access token.
    ///   - onUnauthorized: A callback for handling session expiry.
    public init(baseURL: URL,
                isRememberMeEnabled: @escaping @Sendable () -> Bool = { false },
                tokenProvider: @escaping @Sendable () async -> String? = { nil },
                onUnauthorized: (@Sendable () -> Void)? = nil,
                onTokenRefreshed: (@Sendable (AuthResponse) -> Void)? = nil,
                tokenExpiry: TimeInterval = 3600) {
        self.baseURL = baseURL
        self.tokenExpiry = tokenExpiry
        self.isRememberMeEnabled = isRememberMeEnabled
        self.tokenProvider = tokenProvider
        self.onUnauthorized = onUnauthorized
        self.onTokenRefreshed = onTokenRefreshed
    }
}
