//
//  AuthError.swift
//  PlayGrid
//

import Foundation

enum AuthError: LocalizedError, Equatable {
    case invalidCredentials
    case emailAlreadyInUse
    case emaiAlreadyInUse
    case network
    case unknown(message: String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid credentials"
        case .emailAlreadyInUse, .emaiAlreadyInUse:
            return "Email already in use"
        case .network:
            return "Network error"
        case .unknown(let message):
            return message
        }
    }
}
