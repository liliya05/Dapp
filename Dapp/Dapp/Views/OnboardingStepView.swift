//
//  OnboardingStepView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import SwiftUI

struct OnboardingStepView: View {
    let step: OnboardingStep

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer(minLength: geo.size.height * 0.05)
                
                ZStack {
                    switch step.id {
                    case 0:
                        Image("vibeemoji")
                            .resizable()
                            .scaledToFit()
                            .frame(height: geo.size.height * 0.4)
                            .offset(y: -geo.size.height * 0.05)
                    case 1:
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.9))
                                .frame(width: geo.size.width * 0.6, height: geo.size.width * 0.6) // <-- limit circle size
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: geo.size.width * 0.25))
                                .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.3))
                        }
                        .frame(height: geo.size.height * 0.4)
                        .offset(y: -geo.size.height * 0.05)// ensure consistent vertical space
                    case 2:
                        Image("handsclap")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 750, height: 750)
                            .clipped()
                    default:
                        EmptyView()
                    }
                }
                VStack(spacing: 18) {
                    // Title
                    Text(step.id == 2 ? "Keep it moving!" : step.title)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    // Description
                    Text(step.id == 2 ?
                         "When you find someone, dap up to pass the vibe. Both Bearers and Seekers are moving - stay alert!" :
                         step.description)
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, geo.size.width * 0.1)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .offset(y: step.id == 2 ? -geo.size.height * 0.3 : 0)
                Spacer(minLength: geo.size.height * 0.2)
            }
            .frame(width: geo.size.width, height: geo.size.height)        }
    }
}




#Preview {
    OnboardingStepView(step: OnboardingStep.steps[2])
}

