//
//  ConnectionSuccessView.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI

struct ConnectionSuccessView: View {
    @Binding var isShowing: Bool
    var didReceiveVibe: Bool = false
    
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                if didReceiveVibe {
                    Text("You received\nthe vibe!")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 70))
                        .foregroundColor(Color(hex: "FFD700"))
                        .scaleEffect(scale)
                        .opacity(opacity)
                    
                    Text("You're now the\nVibe Bearer!")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                    
                    Text("Walk around and find others\nto pass it along!")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                } else {
                    Text("You passed\nthe vibe!")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Image(systemName: "figure.2.arms.open")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                        .scaleEffect(scale)
                        .opacity(opacity)
                    
                    Text("You're now a\nVibe Seeker!")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                    
                    Text("Use the hint to find the\nnew Vibe Bearer!")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                
                Button(action: {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isShowing = false
                    }
                }) {
                    Text("Continue Playing")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 55)
                        .background(
                            RoundedRectangle(cornerRadius: 28)
                                .fill(Color.white.opacity(0.25))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
                .padding(.top, 5)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 35)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "4a2c6f"),
                                Color(hex: "2d1b4e")
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 35)
                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.5), radius: 40)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}
