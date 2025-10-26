//
//  ContentView.swift
//  Dapp
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    
    var body: some View {
        Group {
            if firebaseAuthManager.isAuthenticated {
                MainTabView()
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            } else {
                WelcomeScreen()
                    .environmentObject(userManager)
                    .environmentObject(firebaseAuthManager)
            }
        }
    }
}

// Main Tab View


// Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: String
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(
                icon: "person.2.fill",
                label: "People",
                isSelected: selectedTab == "people",
                action: { selectedTab = "people" }
            )
            
            TabBarButton(
                icon: "gamecontroller.fill",
                label: "Game",
                isSelected: selectedTab == "game",
                action: { selectedTab = "game" }
            )
            
            TabBarButton(
                icon: "person.fill",
                label: "Profile",
                isSelected: selectedTab == "profile",
                action: { selectedTab = "profile" }
            )
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 15)
        .background(
            Color.white.opacity(0.1)
                .blur(radius: 20)
        )
        .cornerRadius(30)
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
    }
}

struct TabBarButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : .white.opacity(0.5))
            .frame(maxWidth: .infinity)
        }
    }
}
