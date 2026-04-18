//
//  NetworkSDKProtocol.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 17/04/26.
//


public protocol NetworkSDKProtocol: Sendable {
    var authRepository: any AuthRepositoryProtocol { get }
    var messageRepository: any MessageRepositoryProtocol { get }
}
