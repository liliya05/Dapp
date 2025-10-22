//
//  UserManager.swift
//  Dapp
//
//  Created by Ivaila Yacheva 
//

import Foundation

class UserManager: ObservableObject {
    
    @Published var currentUser: User?
    @Published var isLoggedIn = false
    
    private let userKey = "savedUser"
    
    init() {
        loadUser()
    }
    
    func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
            self.currentUser = user
            self.isLoggedIn = true
        }
    }
    
    func loadUser() {
        if let savedUser = UserDefaults.standard.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(User.self, from: savedUser) {
            self.currentUser = decoded
            self.isLoggedIn = true
        }
    }
    
    func userExists() -> Bool {
        return currentUser != nil
    }
    
//validations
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
    }
    
    func updateUser(_ user: User) {
        saveUser(user)
    }
}
