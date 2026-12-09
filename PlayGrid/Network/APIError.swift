//
//  APIError.swift
//  PlayGrid
//

import Foundation

enum APIError: Error, LocalizedError, Equatable {
    case unauthorized
    case expired
    case invalidBody
    case invalidAmount
    case insufficientFunds
    case sameAccount
    case noAccount
    case notFound
    case beneficiaryNotFound
    case destAccountNotFound
    case accountExists
    case internalError
    case networkError(String)
    case decodingError(String)
    case unknown(code: Int?, message: String)

    static func from(codeString: String, statusCode: Int, message: String) -> APIError {
        switch codeString.lowercased() {
        case "unauthorized": return .unauthorized
        case "expired": return .expired
        case "invalid_body": return .invalidBody
        case "invalid_amount": return .invalidAmount
        case "insufficient_funds": return .insufficientFunds
        case "same_account": return .sameAccount
        case "no_account": return .noAccount
        case "not_found": return .notFound
        case "beneficiary_not_found": return .beneficiaryNotFound
        case "dest_account_not_found": return .destAccountNotFound
        case "account_exists": return .accountExists
        case "internal_error": return .internalError
        default:
            if statusCode == 401 { return .unauthorized }
            return .unknown(code: statusCode, message: message)
        }
    }

    var requiresReauthentication: Bool {
        switch self {
        case .unauthorized, .expired:
            return true
        default:
            return false
        }
    }
    
    var isAPIExpired: Bool {
        switch self {
        case .expired:
            return true
        default:
            return false
        }
    }

    var errorDescription: String? {
        switch self {
        case .unauthorized: return "No autorizado. Inicie sesión nuevamente."
        case .expired: return "La sesión ha expirado."
        case .invalidBody: return "Cuerpo de petición inválido."
        case .invalidAmount: return "Monto inválido."
        case .insufficientFunds: return "Fondos insuficientes."
        case .sameAccount: return "No se puede realizar una transferencia a la misma cuenta."
        case .noAccount: return "No posee una cuenta activa."
        case .notFound: return "Recurso no encontrado."
        case .beneficiaryNotFound: return "Beneficiario no encontrado."
        case .destAccountNotFound: return "Cuenta destino no encontrada."
        case .accountExists: return "La cuenta ya existe."
        case .internalError: return "Error interno del servidor."
        case .networkError(let msg): return "Error de red: \(msg)"
        case .decodingError(let msg): return "Error de respuesta: \(msg)"
        case .unknown(_, let msg): return msg.isEmpty ? "Error desconocido." : msg
        }
    }
}
