//
//  UserDetailView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 23/10/2025.
//
import SwiftUI

struct UserDetailView: View {
    let user: User
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.top, 60)
                .padding(.bottom, 30)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        // Profile picture
                        Circle()
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 120, height: 120)
                            .overlay(
                                Text(user.firstName.prefix(1) + user.lastName.prefix(1))
                                    .font(.system(size: 45, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .padding(.bottom, 10)
                        
                        // Name and username
                        VStack(spacing: 8) {
                            Text(user.fullName)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("@\(user.username)")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.bottom, 20)
                        
                        // User details
                        VStack(spacing: 20) {
                            UserDetailRow(label: "Gender", value: user.gender)
                            UserDetailRow(label: "Age", value: "\(user.age)")
                            UserDetailRow(label: "Study Program", value: user.studyProgram)
                            UserDetailRow(label: "Height", value: "\(user.height) cm")
                            UserDetailRow(label: "Hair Color", value: user.hairColor)
                            UserDetailRow(label: "Hair Length", value: user.hairLength)
                            
                            // Interests
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Interests")
                                    .foregroundColor(.white.opacity(0.6))
                                    .font(.system(size: 13, weight: .medium))
                                
                                FlowLayout(spacing: 8) {
                                    ForEach(user.interests, id: \.self) { interest in
                                        Text(interest)
                                            .foregroundColor(.white)
                                            .font(.system(size: 13, weight: .medium))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(Color(hex: "551A95"))
                                            .cornerRadius(18)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 30)
                            .padding(.top, 10)
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
        }
    }
}
