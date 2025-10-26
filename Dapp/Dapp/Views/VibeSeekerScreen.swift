//
//  VibeSeekerScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI
import FirebaseAuth

struct VibeSeekerScreen: View {
    @ObservedObject private var gameData = GameData.shared
    @ObservedObject private var connectionManager = NearbyConnectionManager.shared
    @State private var proximityLevel = "Cold"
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
                
                Spacer()
                
                VStack(spacing: 20) {
                    Text("Hint :")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(gameData.currentGame?.vibeBearerHint ?? "Find the vibe bearer")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 30)
                        .frame(maxWidth: 320)
                    
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.vertical, 20)
                }
                .padding(.bottom, 40)
                
                Text(proximityLevel)
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(proximityLevel == "Hot" ? Color(hex: "FF6B6B") : Color(hex: "87CEEB"))
                    .padding(.bottom, 10)
                
                Text("Walk around to find\npeople and pass the\nvibe")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 30)
                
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
                }
                
                Spacer()
                
                Text("\(formattedTimeRemaining()) remaining")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 40)
                    .id(timerTick)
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
                    didReceiveVibe: true
                )
            }
        }
        .onAppear {
            connectionManager.startBrowsing()
            startTimer()
            
            Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
                proximityLevel = Bool.random() ? "Hot" : "Cold"
            }
            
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
    
    func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timerTick += 1
        }
    }
    
    func getCurrentUserId() -> String? {
        return Auth.auth().currentUser?.uid
    }
    
    private func formattedTimeRemaining() -> String {
        let total = 5 * 60
        let remaining = max(0, total - timerTick)
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct IceBreakerPopup: View {
    @Binding var isShowing: Bool
    let onComplete: () -> Void
    
    let allQuestions = [
        "What's your favorite way to procrastinate?",
        "If you could have dinner with anyone, who would it be?",
        "What's the last thing that made you laugh?",
        "What's your hidden talent?",
        "If you could travel anywhere right now, where would you go?",
        "What's the best advice you've ever received?",
        "What's your go-to karaoke song?",
        "What's something you're really passionate about?",
        "If you could learn any skill instantly, what would it be?"
    ]
    
    @State private var selectedQuestion: String = ""
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("Ice breaker\nquestion :")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(selectedQuestion)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 30)
                    .frame(maxWidth: 280)
                
                Button(action: {
                    isShowing = false
                    onComplete()
                }) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 180, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 30)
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
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.5), radius: 30)
        }
        .onAppear {
            if selectedQuestion.isEmpty {
                selectedQuestion = allQuestions.randomElement() ?? allQuestions[0]
            }
        }
    }
}
