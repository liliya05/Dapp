//
//  PeoplePageView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 24.10.25.
//

import SwiftUI
import FirebaseAuth

struct PeoplPageView: View {
    @StateObject private var connectionManager = FirebaseConnectionManager()
    @State private var selectedUser: User?
    @State private var showUserDetail = false
    
    var body: some View {
        NavigationView {
            ZStack {
                BackgroundGradient()
                
                VStack(spacing: 0) {
                    // Header
                    Text("People")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 60)
                        .padding(.bottom, 20)
                    
                    if connectionManager.isLoading {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)
                        Spacer()
                    } else if connectionManager.connectedUsers.isEmpty {
                        Spacer()
                        VStack(spacing: 15) {
                            Image(systemName: "person.2.slash")
                                .font(.system(size: 60))
                                .foregroundColor(.white.opacity(0.5))
                            
                            Text("No connections yet")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                            
                            Text("Play the game to meet people!")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(connectionManager.connectedUsers) { user in
                                    Button(action: {
                                        selectedUser = user
                                        showUserDetail = true
                                    }) {
                                        PeopleRowView(user: user)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showUserDetail) {
            if let user = selectedUser {
                UserDetailView(user: user)
            }
        }
        .onAppear {
            startListening()
        }
        .onDisappear {
            connectionManager.stopListening()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("RefreshPeoplePage"))) { _ in
            startListening()
        }
    }
    
    private func startListening() {
        guard let myUID = Auth.auth().currentUser?.uid else { return }
        connectionManager.startListeningToConnections(myUID: myUID)
    }
}

struct PeopleRowView: View {
    let user: User
    
    var body: some View {
        HStack(spacing: 15) {
            // Profile picture placeholder
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text(user.firstName.prefix(1))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text("\(user.firstName) \(user.lastName)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                if !user.interests.isEmpty {
                    Text(user.interests.prefix(2).joined(separator: ", "))
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}
