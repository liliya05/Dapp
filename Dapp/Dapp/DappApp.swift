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
    
    var body: some Scene {
        WindowGroup {
            LandingView()
                .environmentObject(userManager)
        }
    }
}
