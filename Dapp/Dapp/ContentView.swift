//
//  ContentView.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//
import SwiftUI

struct ContentView: View {
    @State private var selectedTab = "profile"
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager

    var body: some View {
        MainTabView(selectedTab: $selectedTab)
            .environmentObject(userManager)
            .environmentObject(firebaseAuthManager)
    }
}
