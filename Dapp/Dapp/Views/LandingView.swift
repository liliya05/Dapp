//
//  LandingView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import SwiftUI

struct LandingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            Color.black
                        .ignoresSafeArea()
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                if viewModel.hasCompletedOnboarding {
                    //PeoplePageView()
                } else {
                    OnboardingFlowView()
                        .environmentObject(viewModel)
                }
            }
        }
        .onAppear {
            // Show splash for 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}
