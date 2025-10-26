//
//  UserManager.swift
//  Dapp
//
//  Created by Ivaila Yacheva 
//

import Foundation
import FirebaseFirestore
import Combine

class UserManager: ObservableObject {
    
    @Published var currentUser: User?
    @Published var isLoggedIn = false
    
    private let userKey = "savedUser"
    private var db = Firestore.firestore()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadUser()
    }
    
    
    func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
            self.currentUser = user
            self.isLoggedIn = true
        }
        
        if let firebaseUID = user.firebaseUID {
            syncToFirebase(user: user, firebaseUID: firebaseUID)
        }
    }
    
    func loadUser() {
        if let savedUser = UserDefaults.standard.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(User.self, from: savedUser) {
            self.currentUser = decoded
            self.isLoggedIn = true
        }
    }
    
    func loadUserFromFirebase(firebaseUID: String, completion: @escaping (Bool) -> Void) {
        db.collection("users").document(firebaseUID).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error loading user from Firebase: \(error)")
                completion(false)
                return
            }
            
            guard let data = snapshot?.data() else {
                completion(false)
                return
            }
            
            let user = User(
                firebaseUID: data["firebaseUID"] as? String,
                username: data["username"] as? String ?? "",
                passwordHash: "", // Not stored in Firebase
                salt: "", // Not stored in Firebase
                firstName: data["firstName"] as? String ?? "",
                lastName: data["lastName"] as? String ?? "",
                age: data["age"] as? Int ?? 18,
                studyProgram: data["studyProgram"] as? String ?? "",
                height: data["height"] as? Int ?? 170,
                hairColor: data["hairColor"] as? String ?? "",
                hairLength: data["hairLength"] as? String ?? "",
                gender: data["gender"] as? String ?? "",
                interests: data["interests"] as? [String] ?? [],
                profileImageUrl: data["profileImageUrl"] as? String
            )
            
            self.currentUser = user
            self.isLoggedIn = true
            self.saveUser(user) // Save locally too
            completion(true)
        }
    }
    
    func userExists() -> Bool {
        return currentUser != nil
    }
    
    
    func login(username: String, password: String) -> Bool {
        guard let user = currentUser else { return false }
        
        if user.username == username {
            let isValid = PasswordHasher.verifyPassword(password, hash: user.passwordHash, salt: user.salt)
            if isValid {
                isLoggedIn = true
            }
            return isValid
        }
        return false
    }
    
    
    func logout() {
        isLoggedIn = false
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: userKey)
    }
    
    
    func updateUser(_ user: User) {
        saveUser(user)
    }
    
    
    private func syncToFirebase(user: User, firebaseUID: String) {
        let userData: [String: Any] = [
            "firebaseUID": firebaseUID,
            "username": user.username,
            "firstName": user.firstName,
            "lastName": user.lastName,
            "age": user.age,
            "studyProgram": user.studyProgram,
            "height": user.height,
            "hairColor": user.hairColor,
            "hairLength": user.hairLength,
            "gender": user.gender,
            "interests": user.interests,
            "updatedAt": Timestamp(date: Date())
        ]
        
        db.collection("users").document(firebaseUID).updateData(userData) { error in
            if let error = error {
                print("Error syncing user to Firebase: \(error)")
            } else {
                print("✅ User synced to Firebase successfully")
            }
        }
    }
}
