//
//  SplashView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                Spacer()
                
                Image("handsclap")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 760, height: 760)
                
                VStack(spacing: 10) {
                    Text("Dapp")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Pass the vibe.")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.9))
                }
                .offset(y: -200)
                
                Spacer()
            }
        }
    }
}

#Preview {
    SplashView()
        .frame(width: 390, height: 844)
}
