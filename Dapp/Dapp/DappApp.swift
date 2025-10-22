//
//  DappApp.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

@main
struct DappApp: App {
    @StateObject private var userManager = UserManager()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            if !hasCompletedOnboarding {
                SplashView()
                    .environmentObject(userManager)
            } else {
                ContentView()
                    .environmentObject(userManager)
            }
        }
    }
}
