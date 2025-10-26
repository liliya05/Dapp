//
//  EditProfileScreen.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct EditProfileScreen: View {
    @EnvironmentObject var userManager: UserManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var age: Double = 18
    @State private var studyProgram = ""
    @State private var height: Double = 170
    @State private var hairColor = "Brown"
    @State private var hairLength = "Medium"
    @State private var gender = "Female"
    @State private var selectedInterests: Set<String> = []
    @State private var selectedImage: UIImage?
    @State private var showError = false
    @State private var errorMessage = ""
    
    let genderOptions = ["Female", "Male", "Non-binary", "Other"]
    let hairColorOptions = ["Black", "Brown", "Blonde", "Red", "Gray", "Other"]
    let hairLengthOptions = ["Short", "Medium", "Long"]
    let availableInterests = ["Sports", "Music", "Art", "Technology", "Travel", "Reading", "Gaming", "Cooking", "Photography", "Fitness"]
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Cancel")
                                .font(.system(size: 17))
                        }
                        .foregroundColor(.white)
                    }
                    .padding(.leading, 20)
                    
                    Spacer()
                    
                    Button(action: {
                        saveProfile()
                    }) {
                        Text("Save")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.trailing, 20)
                }
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 30) {
                        Text("Edit Profile")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 10)
                        
                        PhotoPicker(selectedImage: $selectedImage)
                        
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Basic Information")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                            
                            VStack(spacing: 15) {
                                CustomTextField(placeholder: "First Name", text: $firstName)
                                CustomTextField(placeholder: "Last Name", text: $lastName)
                                CustomTextField(placeholder: "Study Program", text: $studyProgram)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Physical Attributes")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                            
                            VStack(spacing: 25) {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Gender")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                        .padding(.horizontal, 30)
                                    
                                    Picker("Gender", selection: $gender) {
                                        ForEach(genderOptions, id: \.self) { option in
                                            Text(option).tag(option)
                                        }
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .padding(.horizontal, 30)
                                }
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text("Age")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.7))
                                        Spacer()
                                        Text("\(Int(age)) years")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 30)
                                    
                                    Slider(value: $age, in: 18...100, step: 1)
                                        .accentColor(.white)
                                        .padding(.horizontal, 30)
                                }
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text("Height")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.7))
                                        Spacer()
                                        Text("\(Int(height)) cm")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 30)
                                    
                                    Slider(value: $height, in: 140...220, step: 1)
                                        .accentColor(.white)
                                        .padding(.horizontal, 30)
                                }
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Hair Color")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                        .padding(.horizontal, 30)
                                    
                                    Picker("Hair Color", selection: $hairColor) {
                                        ForEach(hairColorOptions, id: \.self) { option in
                                            Text(option).tag(option)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .padding(.horizontal, 30)
                                }
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Hair Length")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                        .padding(.horizontal, 30)
                                    
                                    Picker("Hair Length", selection: $hairLength) {
                                        ForEach(hairLengthOptions, id: \.self) { option in
                                            Text(option).tag(option)
                                        }
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .padding(.horizontal, 30)
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Interests")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                            
                            Text("Select at least 3 interests")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.horizontal, 30)
                            
                            FlowLayout(spacing: 10) {
                                ForEach(availableInterests, id: \.self) { interest in
                                    Button(action: {
                                        if selectedInterests.contains(interest) {
                                            selectedInterests.remove(interest)
                                        } else {
                                            selectedInterests.insert(interest)
                                        }
                                    }) {
                                        Text(interest)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 18)
                                            .padding(.vertical, 10)
                                            .background(
                                                selectedInterests.contains(interest) ?
                                                Color(hex: "551A95") : Color.white.opacity(0.2)
                                            )
                                            .cornerRadius(20)
                                    }
                                }
                            }
                            .padding(.horizontal, 30)
                        }
                        
                        if showError {
                            HStack {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundColor(Color(hex: "FF6B6B"))
                                Text(errorMessage)
                                    .foregroundColor(Color(hex: "FF6B6B"))
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .padding(.horizontal, 25)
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
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            loadCurrentUserData()
        }
    }
    
    private func loadCurrentUserData() {
        guard let user = userManager.currentUser else { return }
        
        firstName = user.firstName
        lastName = user.lastName
        age = Double(user.age)
        studyProgram = user.studyProgram
        height = Double(user.height)
        hairColor = user.hairColor
        hairLength = user.hairLength
        gender = user.gender
        selectedInterests = Set(user.interests)
    }
    
    private func saveProfile() {
        showError = false
        
        // Validation
        guard !firstName.isEmpty, !lastName.isEmpty else {
            errorMessage = "First and last name are required"
            showError = true
            return
        }
        
        guard !studyProgram.isEmpty else {
            errorMessage = "Study program is required"
            showError = true
            return
        }
        
        guard selectedInterests.count >= 3 else {
            errorMessage = "Please select at least 3 interests"
            showError = true
            return
        }
        
        guard let currentUser = userManager.currentUser else { return }
        
        let updatedUser = User(
            username: currentUser.username,
            passwordHash: currentUser.passwordHash,
            salt: currentUser.salt,
            firstName: firstName,
            lastName: lastName,
            age: Int(age),
            studyProgram: studyProgram,
            height: Int(height),
            hairColor: hairColor,
            hairLength: hairLength,
            gender: gender,
            interests: Array(selectedInterests)
        )
        
        userManager.updateUser(updatedUser)
        
        presentationMode.wrappedValue.dismiss()
    }
}
