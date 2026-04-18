//
//  NetworkClientProtocol.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 16/04/26.
//

import Foundation

//MARK: NetworkClient Protocol
public protocol NetworkClientProtocol: Sendable {
    var onUnauthorized: (@Sendable () -> Void)? { get set }
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
    func requestVoid(_ endpoint: Endpoint) async throws
}

public struct RetryConfig: Sendable {
    public let maxRetries: Int
    public let retryDelay: TimeInterval
    public let exponentialBackoff: Bool
    
    public init(maxRetries: Int = 3, retryDelay: TimeInterval = 1.0, exponentialBackoff: Bool = true) {
        self.maxRetries = maxRetries
        self.retryDelay = retryDelay
        self.exponentialBackoff = exponentialBackoff
    }
}
