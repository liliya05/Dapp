//
//  OnboardingStep.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import Foundation

struct OnboardingStep: Identifiable {
    let id: Int
    let title: String
    let description: String
    let icon: String
}

extension OnboardingStep {
    static let steps = [
        OnboardingStep(
            id: 0,
            title: "Be the vibe bearer",
            description: "You might get picked!\n\nFind others and pass the vibe - Hot means you’re close, Cold means you’re far.",
            icon: "vibeemoji"
        ),
        OnboardingStep(
            id: 1,
            title: "Find the vibe",
            description: "As a Vibe Seeker, use the hints you see - hair, color, study info, or other - to track the Vibe Bearer.",
            icon: "magnifyingglass"
        ),
        OnboardingStep(
            id: 2,
            title: "Keep it moving!",
            description: "When you find someone, dap up to pass the vibe. Both Bearers and Seekers are moving - stay alert!",
            icon: "handsclap"
        )
    ]
}

