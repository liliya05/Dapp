import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var firebaseAuthManager: FirebaseAuthManager
    @Binding var selectedTab: String // Add this
    @State private var isEditing = false
    @State private var showInfoPopup = false
    
    @State private var profileImage: UIImage?
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var age = 18
    @State private var studyProgram = ""
    @State private var height = 170
    @State private var hairColor = ""
    @State private var hairLength = "Medium"
    @State private var customHairLength = ""
    @State private var gender = "Male"
    @State private var selectedInterests: [String] = []
    
    let genderOptions = ["Male", "Female", "Non-binary", "Prefer not to say"]
    let hairLengthOptions = ["Short", "Medium", "Long", "Bald", "Custom"]
    let interestOptions = ["Art", "Sports", "Books", "Music", "Gaming", "Movies", "Travel", "Cooking", "Photography", "Fitness", "Technology", "Fashion"]
    let maxInterests = 5
    
    var body: some View {
        ZStack {
            BackgroundGradient()
            
            VStack(spacing: 0) {
                headerView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        profilePhotoView
                        editSaveButton
                        genderSection
                        nameSection
                        usernameSection
                        ageSection
                        studyProgramSection
                        heightSection
                        hairColorSectionWithInfo
                        hairLengthSection
                        interestsSection
                        logoutButton
                        
                        Spacer(minLength: 100)
                    }
                }
            }
            VStack {
                Spacer()
                BottomNavBar(selectedTab: $selectedTab)
            }
            
            InfoPopup(isShowing: $showInfoPopup, message: "These details help other players find you when you're chosen as a Vibe Bearer! People can see hints like your hair length, color, or study program to make it easier to locate you during the game.")
        }
        .navigationBarHidden(true)
        .onAppear {
            loadUserData()
        }
    }
    
    private var headerView: some View {
        HStack {
            Text(isEditing ? "Edit Profile" : "Profile")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 30)
        .padding(.top, 60)
        .padding(.bottom, 20)
    }
    
    private var profilePhotoView: some View {
        Group {
            if isEditing {
                PhotoPicker(selectedImage: $profileImage)
                    .padding(.vertical, 10)
            } else {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 120, height: 120)
                    
                    if let image = profileImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                }
                .padding(.vertical, 10)
            }
        }
    }
    
    private var editSaveButton: some View {
        Button(action: {
            if isEditing {
                saveChanges()
            }
            withAnimation {
                isEditing.toggle()
            }
        }) {
            Text(isEditing ? "Save" : "Edit")
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .bold))
                .padding(.horizontal, 35)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color.white, lineWidth: 2)
                )
        }
        .padding(.bottom, 10)
    }
    
    private var genderSection: some View {
        Group {
            if isEditing {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gender")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                    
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
                        }
                        .padding(.vertical, 12)
                    }
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.4))
                        .frame(height: 1)
                }
                .padding(.horizontal, 30)
            } else {
                ProfileField(label: "Gender", value: gender)
            }
        }
    }
    
    private var nameSection: some View {
        Group {
            if isEditing {
                VStack(spacing: 15) {
                    CustomTextField(placeholder: "First Name", text: $firstName)
                    CustomTextField(placeholder: "Last Name", text: $lastName)
                }
            } else {
                ProfileField(label: "Name", value: "\(firstName) \(lastName)")
            }
        }
    }
    
    private var usernameSection: some View {
        ProfileField(label: "Username", value: userManager.currentUser?.username ?? "")
    }
    
    private var ageSection: some View {
        Group {
            if isEditing {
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
            } else {
                ProfileField(label: "Age", value: "\(age)")
            }
        }
    }
    
    private var studyProgramSection: some View {
        Group {
            if isEditing {
                CustomTextField(placeholder: "Study Program", text: $studyProgram)
            } else {
                ProfileField(label: "Study Program", value: studyProgram)
            }
        }
    }
    
    private var heightSection: some View {
        Group {
            if isEditing {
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
            } else {
                ProfileField(label: "Height", value: "\(height) cm")
            }
        }
    }
    
    private var hairColorSectionWithInfo: some View {
        Group {
            if isEditing {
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
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Hair Color")
                            .foregroundColor(.white.opacity(0.6))
                            .font(.system(size: 13, weight: .medium))
                        
                        Text(hairColor)
                            .foregroundColor(.white)
                            .font(.system(size: 17, weight: .semibold))
                        
                        Rectangle()
                            .fill(Color.white.opacity(0.4))
                            .frame(height: 1)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        showInfoPopup = true
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal, 30)
            }
        }
    }
    
    private var hairLengthSection: some View {
        Group {
            if isEditing {
                VStack(spacing: 15) {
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
                }
            } else {
                ProfileField(label: "Hair Length", value: hairLength)
            }
        }
    }
    
    private var interestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isEditing ? "Select interests (Max \(maxInterests))" : "Interests")
                .foregroundColor(.white)
                .font(.system(size: 15, weight: .semibold))
                .padding(.horizontal, 30)
            
            InterestsFlowView(
                interests: interestOptions,
                selected: $selectedInterests,
                isEditing: isEditing,
                maxSelection: maxInterests
            )
            .padding(.horizontal, 30)
        }
    }
    
    private var logoutButton: some View {
        Button(action: {
            firebaseAuthManager.signOut()
            userManager.logout()
        }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 18))
                Text("Log Out")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(Color.red.opacity(0.6), lineWidth: 2)
            )
            .padding(.horizontal, 30)
        }
        .padding(.top, 20)
    }
    
    func loadUserData() {
        guard let user = userManager.currentUser else { return }
        firstName = user.firstName
        lastName = user.lastName
        age = user.age
        studyProgram = user.studyProgram
        height = user.height
        hairColor = user.hairColor
        hairLength = user.hairLength
        gender = user.gender
        selectedInterests = user.interests
    }
    
    func saveChanges() {
        guard var user = userManager.currentUser else { return }
        
        let finalHairLength = hairLength == "Custom" ? customHairLength : hairLength
        
        user.firstName = firstName
        user.lastName = lastName
        user.age = age
        user.studyProgram = studyProgram
        user.height = height
        user.hairColor = hairColor
        user.hairLength = finalHairLength
        user.gender = gender
        user.interests = selectedInterests
        
        userManager.updateUser(user)
    }
}

struct ProfileField: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .foregroundColor(.white.opacity(0.6))
                .font(.system(size: 13, weight: .medium))
            
            Text(value)
                .foregroundColor(.white)
                .font(.system(size: 17, weight: .semibold))
            
            Rectangle()
                .fill(Color.white.opacity(0.4))
                .frame(height: 1)
        }
        .padding(.horizontal, 30)
    }
}

struct InterestsFlowView: View {
    let interests: [String]
    @Binding var selected: [String]
    let isEditing: Bool
    let maxSelection: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(0..<calculateRows(), id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(getInterestsForRow(row), id: \.self) { interest in
                        interestButton(interest)
                    }
                    Spacer()
                }
            }
        }
    }
    
    func interestButton(_ interest: String) -> some View {
        Button(action: {
            if isEditing {
                toggleInterest(interest)
            }
        }) {
            Text(interest)
                .foregroundColor(.white)
                .font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    selected.contains(interest) ?
                    Color(hex: "551A95") : Color.clear
                )
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.7), lineWidth: 1.5)
                )
        }
        .disabled(!isEditing)
    }
    
    func toggleInterest(_ interest: String) {
        if selected.contains(interest) {
            selected.removeAll { $0 == interest }
        } else {
            if selected.count < maxSelection {
                selected.append(interest)
            }
        }
    }
    
    func calculateRows() -> Int {
        return (interests.count + 2) / 3
    }
    
    func getInterestsForRow(_ row: Int) -> [String] {
        let start = row * 3
        let end = min(start + 3, interests.count)
        return Array(interests[start..<end])
    }
}
