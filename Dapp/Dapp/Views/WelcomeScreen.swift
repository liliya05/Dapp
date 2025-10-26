//
//  WelcomeScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva

import SwiftUI

struct WelcomeScreen: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var showCreateAccount = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                BackgroundGradient()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    Text("Welcome\nback !")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30)
                        .padding(.bottom, 100)
                    
                    CustomTextField(placeholder: "Email", text: $email)
                        .padding(.bottom, 35)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    
                    CustomTextField(placeholder: "Password", text: $password, isSecure: true)
                        .padding(.bottom, 50)
                    
                    if showError {
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(Color(hex: "FF6B6B"))
                            Text(errorMessage)
                                .foregroundColor(Color(hex: "FF6B6B"))
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .padding(.horizontal, 25)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "FF6B6B").opacity(0.15))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "FF6B6B").opacity(0.3), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, 30)
                        .padding(.bottom, 25)
                    }
                    
                    Button(action: {
                        handleLogin()
                    }) {
                        Text("Login")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(Color.white, lineWidth: 2.5)
                            )
                            .padding(.horizontal, 30)
                    }
                    .padding(.bottom, 28)
                    
                    NavigationLink(
                        destination: CreateAccountScreen(),
                        isActive: $showCreateAccount
                    ) {
                        Button(action: {
                            showCreateAccount = true
                        }) {
                            Text("Create a New Account")
                                .foregroundColor(.white)
                                .font(.system(size: 15, weight: .semibold))
                                .underline()
                        }
                    }
                    
                    Spacer()
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func handleLogin() {
        showError = false
        
        if email.isEmpty || password.isEmpty {
            errorMessage = "Please fill in all fields"
            showError = true
            return
        }
        
        firebaseAuthManager.signIn(email: email, password: password) { success, error in
            if !success {
                errorMessage = error ?? "Invalid email or password"
                showError = true
                return
            }
            

            if let firebaseUID = firebaseAuthManager.currentFirebaseUser?.uid {
                userManager.loadUserFromFirebase(firebaseUID: firebaseUID) { success in
                    if success {
                        print("✅ User data loaded successfully")
                    } else {
                        print("⚠️ Failed to load user data from Firebase")
                    }
                }
            }
        }
    }
}
