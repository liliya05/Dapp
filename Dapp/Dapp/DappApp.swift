//
//  DappApp.swift
//  Dapp
//
//  Main App Entry Point
//

import SwiftUI
import Firebase

@main
struct DappApp: App {
    @StateObject private var userManager = UserManager()
    @StateObject private var firebaseAuthManager = FirebaseAuthManager()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            LandingView()
                .environmentObject(userManager)
                .environmentObject(firebaseAuthManager)
        }
    }
}
