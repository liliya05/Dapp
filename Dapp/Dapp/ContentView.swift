//
//  ContentView.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 22.10.25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userManager: UserManager
    
    var body: some View {
        Group {
            if userManager.isLoggedIn {
                ProfileScreen()
            } else {
                WelcomeScreen()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(UserManager())
}
