//
//  OnboardingViewModel.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//


import Foundation
import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    
    @Published var currentStep = 0
    @Published var hasCompletedOnboarding = false
    
    let steps = OnboardingStep.steps
    
    init() {
        // Load saved onboarding status
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
    
    var isLastStep: Bool {
        currentStep == steps.count - 1
    }
    
    func nextStep() {
        print("Next tapped - current step: \(currentStep)")
        if currentStep < steps.count - 1 {
            currentStep += 1
            print("Moved to step: \(currentStep)")
        } else {
            print("Completing onboarding")
            completeOnboarding()
        }
    }
    
    func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }
    
    func skipOnboarding() {
        completeOnboarding()
    }
    
    private func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
}
