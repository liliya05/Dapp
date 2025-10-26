//
//  VibeBearerScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct VibeBearerScreen: View {
    @StateObject private var gameData = GameData.shared
    @StateObject private var connectionManager = NearbyConnectionManager.shared
    @State private var hintText = ""
    @State private var gameStarted = false
    @State private var showDapAnimation = false
    @State private var showIceBreaker = false
    @State private var showConnectionSuccess = false
    @State private var timerTick = 0
    @State private var connectionMadeWith: String?
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(action: {
                        connectionManager.stopAdvertising() 
                        connectionManager.disconnectAll()
                        gameData.leaveGame(username: getCurrentUserId()!)
                        
                        NotificationCenter.default.post(name: NSNotification.Name("RefreshPeoplePage"), object: nil)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                            Text("Leave Game")
                                .font(.system(size: 15, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.2))
                        )
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 20)
                }
                
                if !gameStarted {
                    VStack(spacing: 0) {
                        Spacer()
                        
                        Text("You are the\nvibe bearer")
                            .font(.system(size: 46, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 80)
                        
                        Text("Type something specific for\nyour appearance today :")
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 30)
                        
                        TextField("", text: $hintText)
                            .placeholder(when: hintText.isEmpty) {
                                Text("e.g., red hoodie, glasses")
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            .foregroundColor(.white)
                            .font(.system(size: 18))
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(width: 280)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                            )
                            .padding(.bottom, 60)
                        
                        Button(action: {
                            if !hintText.isEmpty {
                                updateHintInFirebase()
                                gameStarted = true
                                connectionManager.startAdvertising()
                            }
                        }) {
                            Text("Start game")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 15)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color.white, lineWidth: 2)
                                )
                        }
                        .disabled(hintText.isEmpty)
                        .opacity(hintText.isEmpty ? 0.5 : 1.0)
                        
                        Spacer()
                        
                        Text("\(gameData.timeRemainingFormatted) remaining")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.bottom, 40)
                            .id(timerTick)
                    }
                } else {
                    VStack(spacing: 0) {
                        Spacer()
                        
                        Text("Walk around and\nfind people")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 50)
                        
                        Text("Your hint:")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("\"\(hintText)\"")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.9))
                            .italic()
                            .padding(.bottom, 50)
                        
                        if connectionManager.nearbyPeersFound > 0 {
                            VStack(spacing: 10) {
                                Text("\(connectionManager.nearbyPeersFound) \(connectionManager.nearbyPeersFound == 1 ? "person" : "people") nearby")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.7))
                                
                                Button(action: {
                                    showDapAnimation = true
                                }) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "hand.wave.fill")
                                            .font(.system(size: 24))
                                        Text("Dap Up")
                                            .font(.system(size: 22, weight: .bold))
                                    }
                                    .foregroundColor(.white)
                                    .frame(width: 200, height: 70)
                                    .background(
                                        RoundedRectangle(cornerRadius: 35)
                                            .fill(Color.white.opacity(0.2))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 35)
                                            .stroke(Color.white, lineWidth: 2.5)
                                    )
                                }
                            }
                            .padding(.bottom, 40)
                        } else {
                            Text("Looking for nearby players...")
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.bottom, 40)
                        }
                        
                        Spacer()
                        
                        Text("\(gameData.timeRemainingFormatted) remaining")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.bottom, 40)
                            .id(timerTick)
                    }
                }
            }
            
            if showDapAnimation {
                DapUpAnimationView(isShowing: $showDapAnimation, onComplete: {
                    showIceBreaker = true
                })
            }
            
            if showIceBreaker {
                IceBreakerPopup(isShowing: $showIceBreaker, onComplete: {
                    connectionManager.sendDapUp()
                    showConnectionSuccess = true
                })
            }
            
            if showConnectionSuccess {
                ConnectionSuccessView(
                    isShowing: $showConnectionSuccess,
                    didReceiveVibe: false
                )
            }
        }
        .onAppear {
            connectionManager.startAdvertising()
            startTimer()
            
            NotificationCenter.default.addObserver(
                forName: NSNotification.Name("ConnectionMade"),
                object: nil,
                queue: .main
            ) { notification in
                if let uid = notification.object as? String {
                    self.connectionMadeWith = uid
                    self.showConnectionSuccess = true
                }
            }
        }
        .onDisappear {
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name("ConnectionMade"), object: nil)
        }
    }
    
    func updateHintInFirebase() {
        guard !hintText.isEmpty else { return }
        
        let db = Firestore.firestore()
        let gameRef = db.collection("games").document("currentGameId")
        
        gameRef.updateData([
            "vibeBearerHint": hintText
        ]) { error in
            if let error = error {
                print("Error updating hint: \(error.localizedDescription)")
            } else {
                print("✅ Hint updated: \(hintText)")
            }
        }
    }
    
    func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timerTick += 1
        }
    }
    
    func getCurrentUserId() -> String? {
        return Auth.auth().currentUser?.uid
    }
}
