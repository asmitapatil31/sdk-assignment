//
//  InterceptorProtocol.swift
//  NetworkSDK
//
//  Created by Asmita Patil on 16/04/26.
//
import Foundation

public protocol RequestInterceptor: Sendable {
    func adapt(_ request: URLRequest) async throws -> URLRequest
    func intercept(response: URLResponse, data: Data?, error: Error?) async
}

public extension RequestInterceptor {
    func intercept(response: URLResponse, data: Data?, error: Error?) async {}
}
