//
//  DapUpAnimationView.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 26.10.25.
//

import SwiftUI

struct DapUpAnimationView: View {
    @Binding var isShowing: Bool
    let onComplete: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var handRotation: Double = 0
    @State private var sparkleScale: CGFloat = 0
    @State private var ringScale: CGFloat = 0.5
    @State private var ringOpacity: Double = 1
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                ZStack {
                    ForEach(0..<3) { index in
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            .frame(width: 150, height: 150)
                            .scaleEffect(ringScale + CGFloat(index) * 0.3)
                            .opacity(ringOpacity - Double(index) * 0.3)
                    }
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "FFD700").opacity(0.6),
                                    Color(hex: "FF6B6B").opacity(0.3),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                        .scaleEffect(sparkleScale)
                    
                    HStack(spacing: -20) {
                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(-handRotation))
                        
                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(handRotation))
                            .scaleEffect(x: -1, y: 1)
                    }
                    .scaleEffect(scale)
                    .opacity(opacity)
                    
                    ForEach(0..<8) { index in
                        Image(systemName: "sparkle")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "FFD700"))
                            .offset(
                                x: cos(Double(index) * .pi / 4) * 100,
                                y: sin(Double(index) * .pi / 4) * 100
                            )
                            .scaleEffect(sparkleScale)
                            .opacity(opacity)
                    }
                }
                .frame(height: 200)
                
                VStack(spacing: 15) {
                    Text("Connected!")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(scale)
                        .opacity(opacity)
                    
                    Text("You successfully dapped up")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .opacity(opacity)
                }
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    func startAnimation() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            scale = 1.0
            opacity = 1.0
        }
        
        withAnimation(
            Animation.easeInOut(duration: 0.4)
                .repeatCount(2, autoreverses: true)
                .delay(0.3)
        ) {
            handRotation = 15
        }
        
        withAnimation(
            Animation.easeOut(duration: 0.8)
                .delay(0.4)
        ) {
            sparkleScale = 1.0
        }
        
        withAnimation(
            Animation.easeOut(duration: 1.5)
                .delay(0.3)
        ) {
            ringScale = 1.8
            ringOpacity = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeOut(duration: 0.3)) {
                opacity = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isShowing = false
                onComplete()
            }
        }
    }
}
