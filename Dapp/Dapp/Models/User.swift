//
//  User.swift
//  Dapp
//
//  Created by Ivaila Yacheva 
//

import Foundation

struct User: Codable {
    var username: String
    var passwordHash: String
    var salt: String
    var firstName: String
    var lastName: String
    var age: Int
    var studyProgram: String
    var height: Int // in cm
    var hairColor: String
    var hairLength: String
    var gender: String
    var interests: [String]
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}
