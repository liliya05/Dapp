//
//  ContentView.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager

    var body: some View {
        MainTabView()
    }
}
