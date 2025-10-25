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
    @State private var navigateToProfile = false
    @State private var selectedTab = "profile"
    @State private var isLoggedIn = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundGradient()
                
                VStack(spacing: 0) {
                    Spacer()
                    Text("Welcome\nback!")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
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
                        }
                        .padding()
                    }
                    
                    Button("Login") {
                        handleLogin()
                    }
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 30).stroke(Color.white, lineWidth: 2.5))
                    .padding(.horizontal, 30)
                    
                    NavigationLink(
                        "",
                        destination: ProfileScreen(selectedTab: $selectedTab)
                            .environmentObject(userManager)
                            .environmentObject(firebaseAuthManager),
                        isActive: $navigateToProfile
                    )
                    .hidden()
                    
                    Spacer()
                }
                .onChange(of: firebaseAuthManager.isAuthenticated) { newValue in
                    if newValue {
                        navigateToProfile = true
                    }
                }
                .onChange(of: firebaseAuthManager.currentFirebaseUser) { user in
                            if user != nil {
                                navigateToProfile = true
                            }
                        }
            }
        }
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
            }
            // No need to navigate manually; RootView will detect isAuthenticated
        }
    }
}
