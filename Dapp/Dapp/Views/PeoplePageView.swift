import SwiftUI

struct PeoplePageView: View {
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @EnvironmentObject var connectionManager: ConnectionManager
    @EnvironmentObject var fbConnectionManager: FirebaseConnectionManager

    @Binding var selectedTab: String
    @State private var searchText = ""

    var filteredUsers: [User] {
        if searchText.isEmpty {
            return fbConnectionManager.connectedUsers
        } else {
            return fbConnectionManager.connectedUsers.filter { user in
                user.fullName.lowercased().contains(searchText.lowercased()) ||
                user.username.lowercased().contains(searchText.lowercased()) ||
                user.studyProgram.lowercased().contains(searchText.lowercased())
            }
        }
    }

    var body: some View {
        ZStack {
            BackgroundGradient()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("People")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.top, 60)
                .padding(.bottom, 20)

                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.6))
                        .font(.system(size: 18))

                    TextField("", text: $searchText)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .autocapitalization(.none)
                        .placeholder(when: searchText.isEmpty) {
                            Text("Search connections...")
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

                // User list
                if fbConnectionManager.isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    Spacer()
                } else if filteredUsers.isEmpty {
                    Spacer()
                    VStack(spacing: 15) {
                        Image(systemName: "person.2.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.5))
                        Text("No connections yet")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white.opacity(0.7))
                        Text("Dap up with people in the game\nto add them here!")
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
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
                        .padding(.bottom, 100)
                    }
                }

                Spacer()
            }

            VStack {
                Spacer()
                BottomNavBar(selectedTab: $selectedTab)
                    .padding(.bottom, 20)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            if let myUID = firebaseAuthManager.currentFirebaseUser?.uid {
                fbConnectionManager.fetchConnectedUsersDetails(myUID: myUID) { _ in }
                fbConnectionManager.startListeningToConnections(myUID: myUID)
            }
        }
        .onDisappear {
            fbConnectionManager.stopListening()
        }
    }
}

