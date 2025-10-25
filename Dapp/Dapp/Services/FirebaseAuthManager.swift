//
//  FirebaseAuthManager.swift
//  Dapp
//
//  Created by Liliya Uzunova on 25/10/2025.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class FirebaseAuthManager: ObservableObject {
    @Published var currentFirebaseUser: FirebaseAuth.User?
    @Published var errorMessage: String?
    @Published var isAuthenticated: Bool = false
    private var db = Firestore.firestore()
    
    init() {
        // Check if user is already signed in
        self.currentFirebaseUser = Auth.auth().currentUser
        self.isAuthenticated = currentFirebaseUser != nil
    }
    
    // MARK: - Authentication
    
    func signUp(email: String, password: String, user: User, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }

            if let error = error as NSError? {
                // <-- Add this
                print("Auth error code: \(error.code), domain: \(error.domain), userInfo: \(error.userInfo)")
                
                self.errorMessage = error.localizedDescription
                completion(false, error.localizedDescription)
                return
            }

            guard let firebaseUser = authResult?.user else {
                completion(false, "Failed to create user")
                return
            }

            self.currentFirebaseUser = firebaseUser
            self.isAuthenticated = true

            // Save user data to Firestore
            self.saveUserToFirestore(user: user, firebaseUID: firebaseUser.uid) { success in
                completion(success, success ? nil : "Failed to save user data")
            }
        }
    }
    
    func signIn(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                completion(false, error.localizedDescription)
                return
            }
            
            self.currentFirebaseUser = authResult?.user
            self.isAuthenticated = true
            completion(true, nil)
        }
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            self.currentFirebaseUser = nil
            self.isAuthenticated = false
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Firestore Operations
    
    func saveUserToFirestore(user: User, firebaseUID: String, completion: @escaping (Bool) -> Void) {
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
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("users").document(firebaseUID).setData(userData) { error in
            if let error = error {
                print("Error saving user: \(error.localizedDescription)")
                completion(false)
            } else {
                completion(true)
            }
        }
    }
    
    func fetchUserData(firebaseUID: String, completion: @escaping (User?) -> Void) {
        db.collection("users").document(firebaseUID).getDocument { document, error in
            if let error = error {
                print("Error fetching user: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let document = document, document.exists,
                  let data = document.data() else {
                completion(nil)
                return
            }
            
            let user = User(
                username: data["username"] as? String ?? "",
                passwordHash: "",
                salt: "",
                firstName: data["firstName"] as? String ?? "",
                lastName: data["lastName"] as? String ?? "",
                age: data["age"] as? Int ?? 0,
                studyProgram: data["studyProgram"] as? String ?? "",
                height: data["height"] as? Int ?? 0,
                hairColor: data["hairColor"] as? String ?? "",
                hairLength: data["hairLength"] as? String ?? "",
                gender: data["gender"] as? String ?? "",
                interests: data["interests"] as? [String] ?? []
            )
            
            completion(user)
        }
    }
    
    // Update user presence (online/offline)
    func updateUserPresence(isOnline: Bool) {
        guard let uid = currentFirebaseUser?.uid else { return }
        
        db.collection("users").document(uid).updateData([
            "isOnline": isOnline,
            "lastSeen": Timestamp(date: Date())
        ])
    }
}
