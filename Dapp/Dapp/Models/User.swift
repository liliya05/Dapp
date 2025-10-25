//
//  User.swift
//  Dapp
//
//  Created by Ivaila Yacheva 
//

import Foundation

struct User: Codable {
    var firebaseUID: String? // Add this
    var username: String
    var passwordHash: String
    var salt: String
    var firstName: String
    var lastName: String
    var age: Int
    var studyProgram: String
    var height: Int
    var hairColor: String
    var hairLength: String
    var gender: String
    var interests: [String]
    var profileImageUrl: String? // Add this
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}
