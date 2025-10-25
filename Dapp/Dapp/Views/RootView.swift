//
//  RootView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 25/10/2025.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @EnvironmentObject var userManager: UserManager

    @State private var selectedTab = "profile"

    var body: some View {
        Group {
            if firebaseAuthManager.isAuthenticated {
                MainTabView(selectedTab: $selectedTab)
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            } else {
                WelcomeScreen()
                    .environmentObject(firebaseAuthManager)
            }
        }
        .animation(.easeInOut, value: firebaseAuthManager.isAuthenticated)
    }
}

