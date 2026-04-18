//
//  LoginViewModel.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//
import SwiftUI
import NetworkSDK

extension LoginScreen {
    @MainActor @Observable
    class ViewModel {
        var username: String = ""
        var password: String = ""
        var isLoading: Bool = false
        
        var isFormValid: Bool {
            !username.trimmingCharacters(in: .whitespaces).isEmpty &&
            !password.isEmpty
        }
        
        func signIn(auth: any AuthRepositoryProtocol) async -> Bool {
            isLoading = true
            
            defer { isLoading = false }
            
            do {
                let response = try await auth.login(userName: username.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
                AuthManager.shared.saveAuth(token: response.accessToken, userId: response.userId)
                return true
            } catch {
                error.localizedDescription.showAlert()
                return false
            }
        }
    }
}
