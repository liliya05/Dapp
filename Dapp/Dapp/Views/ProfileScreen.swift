//
//  ProfileScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject var userManager: UserManager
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
                                .fill(Color.red.opacity(0.3))
                        )
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 100)
            }
        }
        .fullScreenCover(isPresented: $showEditProfile) {
            EditProfileView()
                .environmentObject(userManager)
        }
        .alert("Logout", isPresented: $showLogoutConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Logout", role: .destructive) {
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
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
            
            Text(value)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(height: 1)
        }
    }
}

// Full Edit Profile Screen
struct EditProfileView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var userManager: UserManager
    
    @State private var profileImage: UIImage?
    @State private var gender = "Male"
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var age = 18
    @State private var studyProgram = ""
    @State private var height = 170
    @State private var hairColor = ""
    @State private var hairLength = "Medium"
    @State private var customHairLength = ""
    @State private var selectedInterests: [String] = []
    
    @State private var showInfoPopup = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    let genderOptions = ["Male", "Female", "Non-binary", "Prefer not to say"]
    let hairLengthOptions = ["Short", "Medium", "Long", "Bald", "Custom"]
    let interestOptions = ["Art", "Sports", "Books", "Music", "Gaming", "Movies", "Travel", "Cooking", "Photography", "Fitness", "Technology", "Fashion"]
    let maxInterests = 5
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Edit Profile")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 24))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 30)
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        PhotoPicker(selectedImage: $profileImage)
                            .padding(.vertical, 10)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Gender")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .semibold))
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 12))
                            }
                            
                            Menu {
                                ForEach(genderOptions, id: \.self) { option in
                                    Button(action: {
                                        gender = option
                                    }) {
                                        Text(option)
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(gender)
                                        .foregroundColor(.white)
                                        .font(.system(size: 16, weight: .medium))
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(.white.opacity(0.7))
                                        .font(.system(size: 12))
                                }
                                .padding(.vertical, 12)
                            }
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 30)
                        
                        CustomTextField(placeholder: "First Name", text: $firstName)
                        CustomTextField(placeholder: "Last Name", text: $lastName)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Age")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .semibold))
                                Spacer()
                                Text("\(age)")
                                    .foregroundColor(.white)
                                    .font(.system(size: 20, weight: .bold))
                            }
                            
                            Slider(value: Binding(
                                get: { Double(age) },
                                set: { age = Int($0) }
                            ), in: 16...100, step: 1)
                            .accentColor(.white)
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 30)
                        
                        CustomTextField(placeholder: "Study Program", text: $studyProgram)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Height")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .semibold))
                                Spacer()
                                Text("\(height) cm")
                                    .foregroundColor(.white)
                                    .font(.system(size: 20, weight: .bold))
                            }
                            
                            Slider(value: Binding(
                                get: { Double(height) },
                                set: { height = Int($0) }
                            ), in: 140...220, step: 1)
                            .accentColor(.white)
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 30)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Hair Color")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 16, weight: .medium))
                                
                                Spacer()
                                
                                Button(action: {
                                    showInfoPopup = true
                                }) {
                                    Image(systemName: "info.circle")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .padding(.horizontal, 30)
                            
                            ZStack(alignment: .leading) {
                                if hairColor.isEmpty {
                                    Text("Hair Color")
                                        .foregroundColor(.white.opacity(0.5))
                                        .font(.system(size: 16, weight: .medium))
                                        .padding(.horizontal, 30)
                                }
                                
                                TextField("", text: $hairColor)
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .medium))
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 12)
                            }
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                                .padding(.horizontal, 30)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Hair Length")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .semibold))
                                .padding(.horizontal, 30)
                            
                            Menu {
                                ForEach(hairLengthOptions, id: \.self) { option in
                                    Button(action: {
                                        hairLength = option
                                    }) {
                                        Text(option)
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(hairLength)
                                        .foregroundColor(.white)
                                        .font(.system(size: 16, weight: .medium))
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(.white.opacity(0.7))
                                        .font(.system(size: 12))
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 30)
                            }
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                                .padding(.horizontal, 30)
                        }
                        
                        if hairLength == "Custom" {
                            CustomTextField(placeholder: "Custom Hair Length", text: $customHairLength)
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Interests (max 5)")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .semibold))
                                .padding(.horizontal, 30)
                            
                            FlowLayout(spacing: 10) {
                                ForEach(interestOptions, id: \.self) { interest in
                                    Button(action: {
                                        toggleInterest(interest)
                                    }) {
                                        Text(interest)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(
                                                selectedInterests.contains(interest) ?
                                                Color(hex: "551A95") : Color.clear
                                            )
                                            .cornerRadius(20)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 20)
                                                    .stroke(Color.white.opacity(0.7), lineWidth: 1.5)
                                            )
                                    }
                                }
                            }
                            .padding(.horizontal, 30)
                        }
                        .padding(.top, 10)
                        
                        if showError {
                            HStack {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundColor(Color(hex: "FF6B6B"))
                                Text(errorMessage)
                                    .foregroundColor(Color(hex: "FF6B6B"))
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: "FF6B6B").opacity(0.15))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "FF6B6B").opacity(0.3), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal, 30)
                        }
                        
                        Button(action: {
                            saveChanges()
                        }) {
                            Text("Save Changes")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(
                                    RoundedRectangle(cornerRadius: 30)
                                        .stroke(Color.white, lineWidth: 2.5)
                                )
                                .padding(.horizontal, 30)
                        }
                        .padding(.vertical, 30)
                    }
                }
            }
            
            InfoPopup(isShowing: $showInfoPopup, message: "These details help other players find you when you're chosen as a Vibe Bearer! People can see hints like your hair length, color, or study program to make it easier to locate you during the game.")
        }
        .onAppear {
            loadUserData()
        }
    }
    
    func loadUserData() {
        if let user = userManager.currentUser {
            gender = user.gender
            firstName = user.firstName
            lastName = user.lastName
            age = user.age
            studyProgram = user.studyProgram
            height = user.height
            hairColor = user.hairColor
            hairLength = user.hairLength
            selectedInterests = user.interests
        }
    }
    
    func toggleInterest(_ interest: String) {
        if selectedInterests.contains(interest) {
            selectedInterests.removeAll { $0 == interest }
        } else {
            if selectedInterests.count < maxInterests {
                selectedInterests.append(interest)
            }
        }
    }
    
    func saveChanges() {
        showError = false
        
        if firstName.isEmpty || lastName.isEmpty {
            errorMessage = "Please fill in all required fields"
            showError = true
            return
        }
        
        let finalHairLength = hairLength == "Custom" ? customHairLength : hairLength
        
        if let user = userManager.currentUser {
            let updatedUser = User(
                username: user.username,
                passwordHash: user.passwordHash,
                salt: user.salt,
                firstName: firstName,
                lastName: lastName,
                age: age,
                studyProgram: studyProgram,
                height: height,
                hairColor: hairColor,
                hairLength: finalHairLength,
                gender: gender,
                interests: selectedInterests
            )
            
            userManager.updateUser(updatedUser)
            presentationMode.wrappedValue.dismiss()
        }
    }
}
