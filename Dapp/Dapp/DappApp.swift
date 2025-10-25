//
//  DappApp.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI
import FirebaseCore
import Firebase

@main
struct DappApp: App {
    @StateObject private var userManager = UserManager()
    @StateObject private var firebaseAuthManager = FirebaseAuthManager()
    @StateObject private var connectionManager = ConnectionManager()
    @StateObject private var fbConnectionManager = FirebaseConnectionManager()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            LandingView()
                .environmentObject(userManager)
                .environmentObject(firebaseAuthManager)
                .environmentObject(connectionManager)
                .environmentObject(fbConnectionManager)
        }
    }
}

