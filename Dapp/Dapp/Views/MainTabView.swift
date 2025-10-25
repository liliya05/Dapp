//
//  MainTabView.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = "game"
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case "people":
                        PeoplePageView(selectedTab: $selectedTab)
                    case "game":
                        GameLobbyScreen()
                    case "profile":
                        ProfileScreen(selectedTab: $selectedTab)
                    default:
                        GameLobbyScreen()
                    }
                }
                .frame(maxHeight: .infinity)
                
                BottomNavBar(selectedTab: $selectedTab)
                    .padding(.bottom, 20)
            }
        }
    }
}

struct PeopleScreenPlaceholder: View {
    @StateObject private var gameData = MockGameData.shared
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
                .frame(height: 100)
            
            Text("People")
                .font(.system(size: 46, weight: .bold))
                .foregroundColor(.white)
                .padding(.bottom, 20)
            
            Text("Connections made:")
                .font(.system(size: 18))
                .foregroundColor(.white.opacity(0.7))
                .padding(.bottom, 40)
            
            if gameData.connections.isEmpty {
                VStack(spacing: 15) {
                    Text("No connections yet.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Join a game and dap up!")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                }
            } else {
                ScrollView {
                    VStack(spacing: 15) {
                        ForEach(gameData.connections, id: \.self) { username in
                            HStack(spacing: 15) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.2))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(.white)
                                }
                                
                                Text(username)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 15)
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                    }
                    .padding(.horizontal, 30)
                }
            }
            
            Spacer()
        }
    }
}
