import SwiftUI

struct BottomNavBar: View {
    @Binding var selectedTab: String
    
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            
            // People button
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
            
            // Home button
            Button(action: {
                selectedTab = "home"
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 24))
                        .foregroundColor(selectedTab == "home" ? .white : .white.opacity(0.5))
                }
            }
            
            Spacer()
            
            // Profile button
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
        .background(Color(red: 0.15, green: 0.08, blue: 0.25))
    }
}

