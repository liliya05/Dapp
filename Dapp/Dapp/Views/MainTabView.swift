//
//  MainTabView.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @State private var selectedTab = "game"
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            // Content based on selected tab
            switch selectedTab {
            case "people":
                PeoplePageView(selectedTab: $selectedTab)
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            case "game":
                GameLobbyScreen()
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            case "profile":
                ProfileScreen(selectedTab: $selectedTab)
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            default:
                GameLobbyScreen()
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            }
            
            // Tab Bar at bottom
            VStack {
                Spacer()
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
    }
}
