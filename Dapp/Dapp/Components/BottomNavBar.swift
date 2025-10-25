//
//  BottomNavBar.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct BottomNavBar: View {
    @Binding var selectedTab: String
    
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            
            Button(action: {
                selectedTab = "people"
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 24))
                        .foregroundColor(selectedTab == "people" ? .white : .white.opacity(0.5))
                }
            }
            
            Spacer()
            
            Button(action: {
                selectedTab = "game"
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 24))
                        .foregroundColor(selectedTab == "game" ? .white : .white.opacity(0.5))
                }
            }
            
            Spacer()
            
            Button(action: {
                selectedTab = "profile"
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 24))
                        .foregroundColor(selectedTab == "profile" ? .white : .white.opacity(0.5))
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "1a0a2e").opacity(0.95),
                    Color(hex: "0A0015")
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}
