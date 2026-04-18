//
//  sdkassignmentApp.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//

import SwiftUI
import NetworkSDK

@main
struct sdkassignmentApp: App {
    @State private var isLoggedIn = false
    
    private let client: NetworkSDK = NetworkSDK(
        configuration: SDKConfiguration(
            baseURL: URL(string: "https://api.example.com/v1")!,
            isRememberMeEnabled: { UserDefaults.standard.bool(forKey: "keepMeLoggedIn") },
            tokenProvider: { await AuthManager.shared.accessToken ?? "" },
            onUnauthorized: {
                Task { @MainActor in
                    AuthManager.shared.clearAuth()
                    NotificationCenter.default.post(name: .sessionExpired, object: nil)
                }
            },
            onTokenRefreshed: { response in
                Task { @MainActor in
                    AuthManager.shared.saveAuth(token: response.accessToken, userId: response.userId)
                }
            },
            tokenExpiry: 10))
    
    var body: some Scene {
        WindowGroup {
            Group {
                if isLoggedIn {
                    MessageView(isLoggedIn: $isLoggedIn)
                        .environment(\.networkSDK, client)
                } else {
                    LoginScreen(isLoggedIn: $isLoggedIn)
                        .environment(\.networkSDK, client)
                }
            }
            .onAppear {
                isLoggedIn = AuthManager.shared.accessToken != nil
            }
            .onReceive(NotificationCenter.default.publisher(for: .sessionExpired)) { _ in
                withAnimation {
                    isLoggedIn = false
                }
                "Session expired. Please login again".showAlert()
            }
        }
    }
}

private struct NetworkSDKKey: EnvironmentKey {
    static let defaultValue: NetworkSDK? = nil
}

extension EnvironmentValues {
    var networkSDK: NetworkSDK? {
        get { self[NetworkSDKKey.self] }
        set { self[NetworkSDKKey.self] = newValue }
    }
}
