//
//  MainTabView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 25/10/2025.
//
import SwiftUI

struct MainTabView: View {
    @Binding var selectedTab: String
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager

    var body: some View {
        TabView(selection: $selectedTab) {
            PeoplePageView(selectedTab: $selectedTab)
                .tabItem { Label("People", systemImage: "person.2.fill") }
                .tag("people")
            
            ProfileScreen(selectedTab: $selectedTab)
                .environmentObject(userManager)
                .environmentObject(firebaseAuthManager)
                .tabItem { Label("Profile", systemImage: "person.fill") }
                .tag("profile")
        }
        .accentColor(.purple)
        .onAppear {
            // Optional: ensure default tab
            if selectedTab.isEmpty {
                selectedTab = "profile"
            }
        }
    }
}
