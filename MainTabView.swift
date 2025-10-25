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

