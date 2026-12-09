//
//  AuthError.swift
//  PlayGrid
//

import Foundation

public enum AuthError: Error, LocalizedError, Equatable {
    case invalidCredentials
    case emailAlreadyInUse
    case network
    case unknown(String)
    
    public var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Correo electrónico o contraseña incorrectos."
        case .emailAlreadyInUse:
            return "El correo electrónico ya está registrado."
        case .network:
            return "Error de conexión de red. Intenta nuevamente."
        case .unknown(let message):
            return message
        }
    }
}
