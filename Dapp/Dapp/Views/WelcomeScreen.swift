//
//  WelcomeScreen.swift
//  Dapp
//

import SwiftUI

struct WelcomeScreen: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @State private var showLogin = false
    @State private var showSignup = false
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("Welcome to\nDapp")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 20)
                
                Text("Connect with people\naround you")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                VStack(spacing: 15) {
                    Button(action: {
                        showLogin = true
                    }) {
                        Text("Login")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(27.5)
                    }
                    
                    Button(action: {
                        showSignup = true
                    }) {
                        Text("Sign Up")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(
                                RoundedRectangle(cornerRadius: 27.5)
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showLogin) {
            LoginScreen()
                .environmentObject(userManager)
                .environmentObject(firebaseAuthManager)
        }
        .fullScreenCover(isPresented: $showSignup) {
            CreateAccountScreen()
                .environmentObject(userManager)
                .environmentObject(firebaseAuthManager)
        }
    }
}

struct LoginScreen: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @Environment(\.dismiss) var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 20) {
                Text("Login")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.bottom, 20)
                
                TextField("", text: $email)
                    .placeholder(when: email.isEmpty) {
                        Text("Email").foregroundColor(.white.opacity(0.5))
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(12)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                
                SecureField("", text: $password)
                    .placeholder(when: password.isEmpty) {
                        Text("Password").foregroundColor(.white.opacity(0.5))
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(12)
                
                if let error = errorMessage {
                    Text(error)
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }
                
                Button(action: handleLogin) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Login")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.white.opacity(0.2))
                .cornerRadius(25)
                .disabled(isLoading)
                
                Button(action: { dismiss() }) {
                    Text("Cancel")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 40)
        }
    }
    
    private func handleLogin() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        firebaseAuthManager.signIn(email: email, password: password) { success, error in
            isLoading = false
            
            if success {
                if let uid = firebaseAuthManager.currentFirebaseUser?.uid {
                    userManager.loadUserFromFirebase(firebaseUID: uid) { _ in
                        dismiss()
                    }
                }
            } else {
                errorMessage = error ?? "Login failed"
            }
        }
    }
}
