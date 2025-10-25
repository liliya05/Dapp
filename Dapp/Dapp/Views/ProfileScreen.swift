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
    @State private var age = ""
    @State private var studyProgram = ""
    @State private var height = ""
    @State private var hairColor = ""
    @State private var hairLength = ""
    @State private var gender = ""
    @State private var selectedImage: UIImage?
    @State private var showError = false
    @State private var errorMessage = ""
    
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
                
                ScrollView {
                    VStack(spacing: 25) {
                        Text("Edit Profile")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.bottom, 10)
                        
                        // Profile Photo
                        PhotoPicker(selectedImage: $selectedImage)
                            .padding(.bottom, 20)
                        
                        // Form Fields
                        VStack(spacing: 20) {
                            CustomTextField(placeholder: "First Name", text: $firstName)
                            CustomTextField(placeholder: "Last Name", text: $lastName)
                            CustomTextField(placeholder: "Age", text: $age)
                            CustomTextField(placeholder: "Study Program", text: $studyProgram)
                            CustomTextField(placeholder: "Height (cm)", text: $height)
                            CustomTextField(placeholder: "Hair Color", text: $hairColor)
                            CustomTextField(placeholder: "Hair Length", text: $hairLength)
                            CustomTextField(placeholder: "Gender", text: $gender)
                        }
                        
                        if showError {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.system(size: 14))
                                .padding()
                        }
                    }
                    .padding(.horizontal, 30)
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
        age = "\(user.age)"
        studyProgram = user.studyProgram
        height = "\(user.height)"
        hairColor = user.hairColor
        hairLength = user.hairLength
        gender = user.gender
    }
    
    private func saveProfile() {
        guard !firstName.isEmpty, !lastName.isEmpty else {
            errorMessage = "First and last name are required"
            showError = true
            return
        }
        
        guard let ageInt = Int(age), ageInt > 0 else {
            errorMessage = "Please enter a valid age"
            showError = true
            return
        }
        
        guard let heightInt = Int(height), heightInt > 0 else {
            errorMessage = "Please enter a valid height"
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
            age: ageInt,
            studyProgram: studyProgram,
            height: heightInt,
            hairColor: hairColor,
            hairLength: hairLength,
            gender: gender,
            interests: currentUser.interests
        )
        
        userManager.updateUser(updatedUser)
        
        presentationMode.wrappedValue.dismiss()
    }
}
