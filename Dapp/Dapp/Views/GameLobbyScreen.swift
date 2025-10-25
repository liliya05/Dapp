//
//  GameLobbyScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI

struct GameLobbyScreen: View {
    @StateObject private var gameData = MockGameData.shared
    @State private var timerTick = 0
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 100)
                
                Text("Current game :")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 50)
                
                Text("\(gameData.currentGame?.totalPlayers ?? 10) people")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.bottom, 70)
                
                Button(action: {
                    gameData.joinGame()
                }) {
                    Text("Join")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 80)
                        .background(
                            RoundedRectangle(cornerRadius: 40)
                                .stroke(Color.white, lineWidth: 3)
                        )
                }
                .padding(.bottom, 35)
                
                Text("\(gameData.timeRemainingFormatted) remaining")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .id(timerTick)
                
                Spacer()
            }
        }
        .fullScreenCover(isPresented: $gameData.isInGame) {
            if gameData.myRole == .bearer {
                VibeBearerScreen()
            } else {
                VibeSeekerScreen()
            }
        }
        .onAppear {
            startTimer()
        }
    }
    
    func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timerTick += 1
        }
    }
}
