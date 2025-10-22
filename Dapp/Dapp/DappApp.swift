//
//  DappApp.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 22.10.25.
//

import SwiftUI

@main
struct DappApp: App {
    @StateObject private var userManager = UserManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userManager)
        }
    }
}
