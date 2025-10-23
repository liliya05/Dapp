import SwiftUI

struct PeoplePageView: View {
    @Binding var selectedTab: String
    @State private var searchText = ""

    // Hardcoded users
    let users = [
        User(username: "emmaj", passwordHash: "", salt: "", firstName: "Emma", lastName: "Johnson", age: 22, studyProgram: "Computer Science", height: 165, hairColor: "Brown", hairLength: "Long", gender: "Female", interests: ["Sports", "Books", "Technology"]),
        User(username: "liamsmith", passwordHash: "", salt: "", firstName: "Liam", lastName: "Smith", age: 24, studyProgram: "Business Administration", height: 178, hairColor: "Blonde", hairLength: "Short", gender: "Male", interests: ["Sports", "Travel", "Music"]),
        // Add more users if needed
    ]

    var filteredUsers: [User] {
        if searchText.isEmpty { return users }
        return users.filter { user in
            user.fullName.lowercased().contains(searchText.lowercased()) ||
            user.username.lowercased().contains(searchText.lowercased()) ||
            user.studyProgram.lowercased().contains(searchText.lowercased())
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

                // User list
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 15) {
                        ForEach(filteredUsers, id: \.username) { user in
                            PeopleRowView(user: user)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20) // Space for BottomNavBar
                }

                // Bottom nav bar
                BottomNavBar(selectedTab: $selectedTab)
            }
        }
        .navigationBarHidden(true)
    }
}
