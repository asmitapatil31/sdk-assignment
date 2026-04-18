//
//  LoginView.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//
import SwiftUI
import NetworkSDK

struct LoginScreen: View {
    @Binding var isLoggedIn: Bool
    @Environment(\.networkSDK) var networkSDK
    @State var viewModel = ViewModel()
    
    @AppStorage("keepMeLoggedIn") var keepMeLoggedIn: Bool = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer(minLength: 80)
                headerView
                    .padding(.bottom, 32)
                
                loginCard
                    .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
    
    private var headerView: some View {
        VStack(spacing: 8) {
            // App icon
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(.dark)
                .padding(.bottom, 12)
            
            Text("Welcome Back")
                .Mulish(.bold, size: 32)
                .foregroundColor(.dark)
            
            Text("Sign in to your messaging account")
                .Mulish(size: 16)
                .foregroundColor(.dark200)
        }
    }
    
    private var loginCard: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                Text("USERNAME")
                    .Mulish(.semibold, size: 13)
                    .foregroundColor(.dark)
                
                HStack(spacing: 12) {
                    Image(systemName: "person.fill")
                        .foregroundColor(.dark200)
                        .frame(width: 20)
                    
                    TextField("Enter your username", text: $viewModel.username)
                        .Mulish(size: 16)
                        .textType(.username)
                        .disableAutocap()
                        .disableAutocorrection(true)
                }
                .padding(16)
                .background(.slate100)
                .clipShape(type: .roundedRect(12))
            }
            VStack(alignment: .leading, spacing: 16) {
                Text("PASSWORD")
                    .Mulish(.semibold, size: 13)
                    .foregroundColor(.dark)
                
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.dark200)
                        .frame(width: 20)
                    
                    SecureField("Enter your password", text: $viewModel.password)
                        .Mulish(size: 16)
                        .textType(.password)
                }
                .padding(16)
                .background(.slate100)
                .clipShape(type: .roundedRect(12))
            }
            
            // Remember Me toggle
            Toggle(isOn: $keepMeLoggedIn) {
                Text("Keep me signed in")
                    .Mulish(size: 13)
                    .foregroundColor(.dark200)
            }
            .tint(.appBlue)
            .padding(.vertical, 8)
            
            // Login button
            PrimaryButton(title: "Sign In")
                .foregroundStyle(.white)
                .background(.solid(.dark))
                .state(viewModel.isLoading ? .loading : (viewModel.isFormValid ? .enabled : .disabled))
                .onAction {
                    Task {
                        if let auth = networkSDK?.authRepository {
                            if await viewModel.signIn(auth: auth) {
                                withAnimation {
                                    isLoggedIn = true
                                }
                            }
                        }
                    }
                }
                .padding(.top, 8)
        }
    }
}
