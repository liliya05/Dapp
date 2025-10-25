//
//  GameResultsScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI

struct GameResultsScreen: View {
    @StateObject private var gameData = MockGameData.shared
    @Environment(\.presentationMode) var presentationMode
    let didWin: Bool
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                Spacer()
                
                Text("GAME\nOVER")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 60)
                
                if didWin {
                    VStack(spacing: 20) {
                        Text("Vibe reached 10\npeople")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("Most contagious player:")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                        
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 80, height: 80)
                            
                            VStack(spacing: 5) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(Color(hex: "FFD700"))
                                
                                Text("Name")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 20) {
                        Text("Vibe died at 4\npeople")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("Last player to bear the vibe:")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                        
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 80, height: 80)
                            
                            Text("😔")
                                .font(.system(size: 45))
                        }
                    }
                }
                
                Spacer()
                
                Button(action: {
                    gameData.leaveGame()
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Back to menu")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 55)
                        .background(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
                .padding(.bottom, 50)
            }
        }
    }
}
