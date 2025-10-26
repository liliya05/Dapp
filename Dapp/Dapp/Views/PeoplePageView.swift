//
//  PeoplePageView.swift
//  Dapp
//
//  Created by Liliya Uzunova
//

import SwiftUI
import FirebaseAuth

struct PeoplePageView: View {
    @Binding var selectedTab: String
    @State private var searchText = ""
    @State private var users: [User] = []
    @State private var isLoading = true
    @StateObject private var connectionManager = FirebaseConnectionManager()

    var filteredUsers: [User] {
        if searchText.isEmpty { return users }
        return users.filter { user in
            user.fullName.lowercased().contains(searchText.lowercased()) ||
            user.username.lowercased().contains(searchText.lowercased()) ||
            user.studyProgram.lowercased().contains(searchText.lowercased())
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("People")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal, 30)
            .padding(.top, 60)
            .padding(.bottom, 20)

            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                    .font(.system(size: 18))
                TextField("", text: $searchText)
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                    .autocapitalization(.none)
                    .placeholder(when: searchText.isEmpty) {
                        Text("Search people...")
                            .foregroundColor(.white.opacity(0.4))
                            .font(.system(size: 16))
                    }
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                            .font(.system(size: 18))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.15))
            .cornerRadius(12)
            .padding(.horizontal, 30)
            .padding(.bottom, 20)

            if isLoading {
                Spacer()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                Spacer()
            } else if filteredUsers.isEmpty {
                Spacer()
                VStack(spacing: 15) {
                    Image(systemName: "person.2.slash")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text(searchText.isEmpty ? "No connections yet" : "No results")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    if searchText.isEmpty {
                        Text("Play the game to meet people!")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 15) {
                        ForEach(filteredUsers, id: \.username) { user in
                            PeopleRowView(user: user)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 100)
                }
            }
        }
        .onAppear {
            fetchConnections()
            startListening()
            
            // Listen for new connections
            NotificationCenter.default.addObserver(
                forName: NSNotification.Name("ConnectionMade"),
                object: nil,
                queue: .main
            ) { _ in
                fetchConnections()
            }
        }
        .onDisappear {
            connectionManager.stopListening()
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name("ConnectionMade"), object: nil)
        }
    }
    
    func fetchConnections() {
        guard let currentUserUID = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        
        connectionManager.fetchConnectedUsersDetails(myUID: currentUserUID) { error in
            DispatchQueue.main.async {
                isLoading = false
                if error == nil {
                    self.users = connectionManager.connectedUsers
                } else {
                    print("Error fetching connections: \(error!.localizedDescription)")
                }
            }
        }
    }
    
    func startListening() {
        guard let currentUserUID = Auth.auth().currentUser?.uid else { return }
        connectionManager.startListeningToConnections(myUID: currentUserUID)
    }
}
