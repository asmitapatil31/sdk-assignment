//
//  MockRepository.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 17/04/26.
//
import Foundation

public protocol MockFactoryProtocol: Sendable {
    var authProtocol: AuthRepositoryProtocol { get }
    var messageProtocol: MessageRepositoryProtocol { get }
}

public final class MockRepository: MockFactoryProtocol {
    public let authProtocol: any AuthRepositoryProtocol
    public let messageProtocol: any MessageRepositoryProtocol
    
    public init(configuration: SDKConfiguration) {
        let client = NetworkClient(baseURL: configuration.baseURL,
                                   session: .shared,
                                   decoder: .default,
                                   interceptors: [ LoggingInterceptor(),
                                                   AuthInterceptor { await configuration.tokenProvider() }])
        self.authProtocol = AuthRepository(client: client)
        self.messageProtocol = MessageRepository(client: client)
    }
}
