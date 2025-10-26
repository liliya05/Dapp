////
////  MockGameData.swift
////  Dapp
////
////  Created by Ivaila Yacheva on 23.10.25.
////
//
//import Foundation
//
//class MockGameData: ObservableObject {
//    @Published var currentGame: GameSession?
//    @Published var isInGame = false
//    @Published var myRole: PlayerRole = .seeker
//    @Published var connections: [String] = []
//    
//    static let shared = MockGameData()
//    
//    init() {
//        startMockGame()
//    }
//    
//    func startMockGame() {
//        currentGame = GameSession(
//            id: UUID().uuidString,
//            totalPlayers: 10,
//            vibeBearerHint: "The person you are trying to find has red hair"
//        )
//    }
//    
//    func joinGame() {
//        myRole = Bool.random() ? .bearer : .seeker
//        isInGame = true
//        print("🎮 Joined game as: \(myRole == .bearer ? "VIBE BEARER" : "SEEKER")")
//    }
//    
//    func leaveGame() {
//        isInGame = false
//        print("👋 Left game")
//    }
//    
//    func passVibe() {
//        if myRole == .bearer {
//            myRole = .seeker
//        }
//    }
//    
//    func receiveVibe() {
//        myRole = .bearer
//    }
//    
//    func addConnection(username: String) {
//        if !connections.contains(username) {
//            connections.append(username)
//        }
//    }
//    
//    var timeRemaining: Int {
//        let now = Date()
//        let calendar = Calendar.current
//        let components = calendar.dateComponents([.hour, .minute, .second], from: now)
//        
//        let currentMinute = components.minute ?? 0
//        let currentSecond = components.second ?? 0
//        
//        let minutesLeft = 59 - currentMinute
//        let secondsLeft = 60 - currentSecond
//        
//        return (minutesLeft * 60) + secondsLeft
//    }
//    
//    var timeRemainingFormatted: String {
//        let totalSeconds = timeRemaining
//        let minutes = totalSeconds / 60
//        let seconds = totalSeconds % 60
//        return String(format: "%02d:%02d", minutes, seconds)
//    }
//    
//    var isGameOver: Bool {
//        return timeRemaining == 0
//    }
//}
//
//struct GameSession {
//    let id: String
//    let totalPlayers: Int
//    let vibeBearerHint: String
//}
//
//enum PlayerRole {
//    case bearer
//    case seeker
//}
