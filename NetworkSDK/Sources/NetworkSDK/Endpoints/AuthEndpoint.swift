//  AuthEndpoint.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 17/04/26.
//
import Foundation

enum AuthEndpoint: Endpoint {
    case login(LoginRequest)
    case refreshToken
    
    var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .refreshToken:
            return "/auth/refresh"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .login:
            return .post
        case .refreshToken:
            return .post
        }
    }
    
    var body: Encodable? {
        switch self {
        case let .login(request):
            return request
        case .refreshToken:
            return nil
        }
    }
}
