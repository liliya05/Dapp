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
<<<<<<< HEAD
    @State private var tutorialCompleted = false
    
=======
    @State private var selectedTab: String = "home"  // <-- add this

>>>>>>> origin/People
    var body: some View {
        ZStack {
            BackgroundGradient()

            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else if !tutorialCompleted {
                OnboardingFlowView()
                    .environmentObject(viewModel)
            } else if userManager.isLoggedIn {
                MainTabView()
                    .environmentObject(userManager)
            } else {
<<<<<<< HEAD
                WelcomeScreen()
=======
                if !viewModel.hasCompletedOnboarding {
                    OnboardingFlowView()
                        .environmentObject(viewModel)
                } else if userManager.isLoggedIn {
                    // Use a switch based on selectedTab
                    Group {
                        switch selectedTab {
                        case "people":
                            PeoplePageView(selectedTab: $selectedTab)
                        case "profile":
                            ProfileScreen(selectedTab: $selectedTab)
                        default:
                            ProfileScreen(selectedTab: $selectedTab)
                        }
                    }
                    .environmentObject(userManager)
                } else {
                    WelcomeScreen()
                }
>>>>>>> origin/People
            }
        }
        .onAppear {
            tutorialCompleted = false
            
            // splash for 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
        .onChange(of: viewModel.hasCompletedOnboarding) { completed in
            if completed {
                withAnimation {
                    tutorialCompleted = true
                }
            }
        }
    }
}


