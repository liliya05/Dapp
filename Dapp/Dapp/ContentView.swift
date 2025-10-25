//
//  ContentView.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userManager: UserManager
    @State private var selectedTab = "profile" // Default to profile

    var body: some View {
        Group {
            if userManager.isLoggedIn {
                ZStack {
                    // Active screen
                    switch selectedTab {
                    case "people":
                        PeoplePageView(selectedTab: $selectedTab)
//                    case "home":
                        //HomeView(selectedTab: $selectedTab) // If you have a home
                    default:
                        ProfileScreen(selectedTab: $selectedTab)
                    }

                    // Bottom nav always on top
                    VStack {
                        Spacer()
                        BottomNavBar(selectedTab: $selectedTab)
                    }
                }
                .animation(.easeInOut, value: selectedTab)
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
