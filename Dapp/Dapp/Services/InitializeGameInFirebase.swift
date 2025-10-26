//
//  InitializeGameInFirebase.swift
//  Dapp
//
//  Created by Liliya Uzunova on 26/10/2025.
//

import FirebaseFirestore

func initializeGameSession() {
    let db = Firestore.firestore()
    
    let endTime = Date().addingTimeInterval(60 * 60) // 5 minutes
    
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
