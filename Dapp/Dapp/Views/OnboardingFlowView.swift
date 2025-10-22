//
//  OnboardingFlowView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import SwiftUI

struct OnboardingFlowView: View {
    @EnvironmentObject var viewModel: OnboardingViewModel
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if viewModel.currentStep < 2 {
                        Button(action: {
                            viewModel.skipOnboarding()
                        }) {
                            Text("Skip")
                                .foregroundColor(.white)
                                .font(.system(size: 17))
                        }
                        .padding(.trailing, 24)
                        .padding(.top, 16)
                    }
                }
                .frame(height: 60)
                
                // Main content with custom page indicator
                ZStack {
                    TabView(selection: $viewModel.currentStep) {
                        ForEach(viewModel.steps) { step in
                            OnboardingStepView(step: step)
                                .tag(step.id)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    // Custom page indicator
                    VStack {
                        Spacer()
                        
                        HStack(spacing: 8) {
                            ForEach(0..<3) { index in
                                Circle()
                                    .fill(viewModel.currentStep == index ? Color.white : Color.white.opacity(0.3))
                                    .frame(width: 8, height: 8)
                            }
                        }
                        .padding(.bottom, 45)
                    }
                }
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if viewModel.currentStep > 0 {
                        Button(action: {
                            withAnimation {
                                viewModel.previousStep()
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Back")
                                    .font(.system(size: 17, weight: .medium))
                            }
                            .foregroundColor(.white)
                        }
                    } else {
                        Spacer()
                            .frame(width: 80)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation {
                            viewModel.nextStep()
                        }
                    }) {
                        HStack(spacing: 6) {
                            Text(viewModel.currentStep == 2 ? "Done" : "Next")
                                .font(.system(size: 17, weight: .medium))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
    }
}
