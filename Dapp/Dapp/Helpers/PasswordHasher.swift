//
//  PasswordHasher.swift
//  Dapp
//
//  Created by Ivaila Yacheva 
//

import Foundation
import CryptoKit

class PasswordHasher {
    
    static func generateSalt() -> String {
        let salt = UUID().uuidString
        return salt
    }
    
    static func hashPassword(_ password: String, salt: String) -> String {
        let saltedPassword = password + salt
        let inputData = Data(saltedPassword.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    static func verifyPassword(_ password: String, hash: String, salt: String) -> Bool {
        let hashedPassword = hashPassword(password, salt: salt)
        return hashedPassword == hash
    }
}
