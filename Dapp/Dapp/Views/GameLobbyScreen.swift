//
//  GameLobbyScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct GameLobbyScreen: View {
    @StateObject private var gameData = GameData.shared
    @State private var timerTick = 0
    @State private var isJoining = false
    @State private var showInitSuccess = false
    @State private var gameExists = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
#if DEBUG
                if !gameExists {
                    Button(action: {
                        initializeGameSession()
                        showInitSuccess = true
                        checkIfGameExists()
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showInitSuccess = false
                        }
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Initialize Game")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.green.opacity(0.5))
                        .cornerRadius(20)
                    }
                    .padding(.top, 50)
                    
                    if showInitSuccess {
                        Text("✅ Game Created!")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                            .padding(.top, 5)
                    }
                }
#endif
                
                Spacer()
                    .frame(height: 80)
                
                Text("Current game :")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                
                // Player count
                Text("\(gameData.playersInGame.count) \(gameData.playersInGame.count == 1 ? "person" : "people")")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.bottom, 20)
                
                // Live players list
                if !gameData.playersInGame.isEmpty {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(gameData.playersInGame) { player in
                                HStack {
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 8, height: 8)
                                    
                                    Text(player.fullName)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                    
                                    if player.role == "bearer" {
                                        Text("👑")
                                            .font(.system(size: 12))
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal, 30)
                    }
                    .frame(maxHeight: 200)
                    .padding(.bottom, 20)
                }
                
                // Join button
                Button(action: {
                    guard !isJoining else { return }
                    isJoining = true
                    gameData.joinGame { success in
                        isJoining = false
                        if !success {
                            print("Failed to join game")
                        }
                    }
                }) {
                    if isJoining {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(width: 200, height: 80)
                    } else {
                        Text("Join")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 80)
                            .background(
                                RoundedRectangle(cornerRadius: 40)
                                    .stroke(Color.white, lineWidth: 3)
                            )
                    }
                }
                .disabled(isJoining)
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
            checkIfGameExists()
        }
    }
    
    func checkIfGameExists() {
        gameExists = gameData.currentGame != nil
    }
    
    func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timerTick += 1
        }
    }
    
    
    // Initialize game function
    func initializeGameSession() {
        let db = Firestore.firestore()
        
        // Set end time to 5 minutes from now
        let endTime = Date().addingTimeInterval(5 * 60)
        
        let gameData: [String: Any] = [
            "endTime": Timestamp(date: endTime),
            "totalPlayers": 0,
            "vibeBearerHint": "Look for someone unique!",
            "vibeBearerUID": "",
            "players": [],
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("games").document("currentGameId").setData(gameData) { error in
            if let error = error {
                print("❌ Error creating game: \(error.localizedDescription)")
            } else {
                print("✅ Game initialized successfully!")
                print("Game ends at: \(endTime)")
            }
        }
    }
}
