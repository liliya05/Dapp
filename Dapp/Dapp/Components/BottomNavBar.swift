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
                VStack(spacing: 6) {
                    Image(systemName: selectedTab == "people" ? "person.3.fill" : "person.3")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(selectedTab == "people" ? .white : .white.opacity(0.5))
                }
                .frame(width: 70, height: 60)
            }
            
            Spacer()
            
            Button(action: {
                selectedTab = "game"
            }) {
                VStack(spacing: 6) {
                    Image(systemName: selectedTab == "game" ? "gamecontroller.fill" : "gamecontroller")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(selectedTab == "game" ? .white : .white.opacity(0.5))
                }
                .frame(width: 70, height: 60)
            }
            
            Spacer()
            
            Button(action: {
                selectedTab = "profile"
            }) {
                VStack(spacing: 6) {
                    Image(systemName: selectedTab == "profile" ? "person.fill" : "person")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(selectedTab == "profile" ? .white : .white.opacity(0.5))
                }
                .frame(width: 70, height: 60)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(.clear)
    }
}
