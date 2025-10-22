//
//  InfoPopup.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct InfoPopup: View {
    @Binding var isShowing: Bool
    let message: String
    
    var body: some View {
        ZStack {
            if isShowing {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isShowing = false
                        }
                    }
                
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isShowing = false
                            }
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 32, height: 32)
                                
                                Image(systemName: "xmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.top, 15)
                        .padding(.trailing, 15)
                    }
                    
                    Text(message)
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .medium))
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 30)
                        .padding(.top, 5)
                        .padding(.bottom, 35)
                }
                .frame(width: 300)
                .background(
                    RoundedRectangle(cornerRadius: 25)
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
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.5), radius: 30, x: 0, y: 15)
                .scaleEffect(isShowing ? 1.0 : 0.8)
                .opacity(isShowing ? 1 : 0)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isShowing)
    }
}

