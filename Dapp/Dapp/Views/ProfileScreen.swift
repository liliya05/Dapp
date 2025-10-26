//
//  ProfileScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @Binding var selectedTab: String
    @State private var showEditProfile = false
    @State private var showLogoutConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 80)

                Text("Profile")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)

                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 120, height: 120)

                    Image(systemName: "person.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 25)

                Button(action: {
                    showEditProfile = true
                }) {
                    Text("Edit")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 140, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 35)

                if let user = userManager.currentUser {
                    VStack(alignment: .leading, spacing: 20) {
                        ProfileInfoRow(label: "Gender", value: user.gender)
                        ProfileInfoRow(label: "Name", value: user.fullName)
                        ProfileInfoRow(label: "Username", value: user.username)
                        ProfileInfoRow(label: "Age", value: "\(user.age)")
                        ProfileInfoRow(label: "Study Program", value: user.studyProgram)
                        ProfileInfoRow(label: "Height", value: "\(user.height) cm")
                        ProfileInfoRow(label: "Hair", value: "\(user.hairColor), \(user.hairLength)")
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }

                Button(action: {
                    showLogoutConfirm = true
                }) {
                    Text("Logout")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                        )
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileScreen()
        }
        .alert("Logout", isPresented: $showLogoutConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Logout", role: .destructive) {
                firebaseAuthManager.signOut()
                userManager.logout()
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
    }
}

struct ProfileInfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
            
            Text(value)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}
