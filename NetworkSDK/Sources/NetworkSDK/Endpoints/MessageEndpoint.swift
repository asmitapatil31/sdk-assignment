//  MessageEndpoint.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 17/04/26.
//
import Foundation

enum MessageEndpoint: Endpoint {
    case sendMessage(SendMessageRequest)
    case fetchMessages(userId: String)
    
    var path: String {
        switch self {
        case .sendMessage:
            return "/messages/send"
        case .fetchMessages:
            return "/messages"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .sendMessage:
            return .post
        case .fetchMessages:
            return .get
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .sendMessage:
            return nil
        case let .fetchMessages(userId):
            return [URLQueryItem(name: "userId", value: userId)]
        }
    }
    
    var body: Encodable? {
        switch self {
        case let .sendMessage(request):
            return request
        case .fetchMessages:
            return nil
        }
    }
}
