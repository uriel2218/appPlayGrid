//
//  UserProfile.swift
//  PlayGrid
//

import Foundation

enum UserGenre: String, Codable, Equatable {
    case male
    case female
}

struct UserProfile: Codable, Equatable {
    let id: String
    let name: String
    let email: String
    let lastName: String
    let userName: String
    let phone: String
    let bornDate: String
    let genre: UserGenre
    
    init(id: String, name: String, email: String, lastName: String, userName: String, phone: String, bornDate: String, genre: UserGenre) {
        self.id = id
        self.name = name
        self.email = email
        self.lastName = lastName
        self.userName = userName
        self.phone = phone
        self.bornDate = bornDate
        self.genre = genre
    }
}

enum UserRepositoryError: Error, LocalizedError, Equatable {
    case userNotFound
    case saveFailed(String)
    case fetchFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "El usuario no fue encontrado en Firestore."
        case .saveFailed(let message):
            return "Error al guardar el perfil: \(message)"
        case .fetchFailed(let message):
            return "Error al obtener el perfil: \(message)"
        }
    }
}
