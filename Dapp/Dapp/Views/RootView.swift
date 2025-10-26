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

    var body: some View {
        Group {
            if firebaseAuthManager.isAuthenticated {
                MainTabView()
            } else {
                WelcomeScreen()
            }
        }
        .animation(.easeInOut, value: firebaseAuthManager.isAuthenticated)
    }
}
