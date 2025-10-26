//
//  User.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import Foundation

struct User: Codable, Identifiable {
    var id: String { firebaseUID ?? UUID().uuidString }  
    var firebaseUID: String?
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
    var profileImageUrl: String?
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
    
    enum CodingKeys: String, CodingKey {
        case firebaseUID
        case username
        case passwordHash
        case salt
        case firstName
        case lastName
        case age
        case studyProgram
        case height
        case hairColor
        case hairLength
        case gender
        case interests
        case profileImageUrl
    }
}
