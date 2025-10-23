//
//  PeoplRowView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 23/10/2025.
//

import SwiftUI

struct PeopleRowView: View {
    let user: User
    @State private var showDetails = false
    
    var body: some View {
        Button(action: {
            showDetails = true
        }) {
            HStack(spacing: 15) {
                // Profile picture placeholder
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 55, height: 55)
                    .overlay(
                        Text(user.firstName.prefix(1) + user.lastName.prefix(1))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.fullName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("@\(user.username)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
        }
        .sheet(isPresented: $showDetails) {
            UserDetailView(user: user)
        }
    }
}
