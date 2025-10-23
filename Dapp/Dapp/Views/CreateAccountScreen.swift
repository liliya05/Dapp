import SwiftUI

struct CreateAccountScreen: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var userManager: UserManager
    
    @State private var profileImage: UIImage?
    @State private var gender = "Male"
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var username = ""
    @State private var age = 18
    @State private var studyProgram = ""
    @State private var height = 170
    @State private var hairColor = ""
    @State private var hairLength = "Medium"
    @State private var customHairLength = ""
    @State private var selectedInterests: [String] = []
    @State private var password = ""
    @State private var confirmPassword = ""
    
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
                    
                    Text("Create account")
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
                        CustomTextField(placeholder: "Username", text: $username)
                        CustomTextField(placeholder: "Password", text: $password, isSecure: true)
                        CustomTextField(placeholder: "Confirm Password", text: $confirmPassword, isSecure: true)
                        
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
                                    .autocapitalization(.none)
                                    .padding(.horizontal, 30)
                            }
                            .padding(.vertical, 8)
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                                .padding(.horizontal, 30)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Hair Length")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .semibold))
                            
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
                                }
                                .padding(.vertical, 12)
                            }
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.4))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 30)
                        
                        if hairLength == "Custom" {
                            CustomTextField(placeholder: "Custom Hair Length", text: $customHairLength)
                        }
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Select interests (Max \(maxInterests))")
                                .foregroundColor(.white)
                                .font(.system(size: 15, weight: .semibold))
                                .padding(.horizontal, 30)
                            
                            FlowLayout(spacing: 10) {
                                ForEach(interestOptions, id: \.self) { interest in
                                    Button(action: {
                                        toggleInterest(interest)
                                    }) {
                                        Text(interest)
                                            .foregroundColor(.white)
                                            .font(.system(size: 13, weight: .medium))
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
                            createAccount()
                        }) {
                            Text("Create Account")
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
        .navigationBarHidden(true)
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
    
    func createAccount() {
        showError = false
        
        if firstName.isEmpty || lastName.isEmpty || username.isEmpty || password.isEmpty {
            errorMessage = "Please fill in all required fields"
            showError = true
            return
        }
        
        let usernameRegex = "^[a-zA-Z0-9_]{3,20}$"
        let usernamePredicate = NSPredicate(format: "SELF MATCHES %@", usernameRegex)
        if !usernamePredicate.evaluate(with: username) {
            errorMessage = "Username: 3-20 chars, letters/numbers only"
            showError = true
            return
        }
        
        if password.count < 8 {
            errorMessage = "Password must be at least 8 characters"
            showError = true
            return
        }
        
        if !password.contains(where: { $0.isUppercase }) {
            errorMessage = "Password needs uppercase letter"
            showError = true
            return
        }
        
        if !password.contains(where: { $0.isNumber }) {
            errorMessage = "Password needs a number"
            showError = true
            return
        }
        
        if password != confirmPassword {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }
        
        let finalHairLength = hairLength == "Custom" ? customHairLength : hairLength
        
        let salt = PasswordHasher.generateSalt()
        let hashedPassword = PasswordHasher.hashPassword(password, salt: salt)
        
        let newUser = User(
            username: username,
            passwordHash: hashedPassword,
            salt: salt,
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
        
        userManager.saveUser(newUser)
        presentationMode.wrappedValue.dismiss()
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize
        var positions: [CGPoint]
        
        init(in width: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var positions: [CGPoint] = []
            var size: CGSize = .zero
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let subviewSize = subview.sizeThatFits(.unspecified)
                
                if currentX + subviewSize.width > width && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                lineHeight = max(lineHeight, subviewSize.height)
                currentX += subviewSize.width + spacing
                size.width = max(size.width, currentX - spacing)
            }
            
            size.height = currentY + lineHeight
            self.size = size
            self.positions = positions
        }
    }
}
