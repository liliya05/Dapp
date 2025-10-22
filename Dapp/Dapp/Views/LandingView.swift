//
//  LandingView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import SwiftUI

struct LandingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @EnvironmentObject var userManager: UserManager
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                if !viewModel.hasCompletedOnboarding {
                    OnboardingFlowView()
                        .environmentObject(viewModel)
                } else if userManager.isLoggedIn {
                    ProfileScreen()
                } else {
                    WelcomeScreen()
                }
            }
        }
        .onAppear {
            // Load onboarding status
            viewModel.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
            
            // Show splash for 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}
