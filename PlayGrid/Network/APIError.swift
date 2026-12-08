import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int, message: String?)
    case decodingError(Error)
    case encodingError(Error)
    case networkError(Error)
    case unauthorized
    case serverError(message: String)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "La URL especificada es inválida."
        case .invalidResponse:
            return "La respuesta del servidor es inválida."
        case .httpError(let statusCode, let message):
            return message ?? "Error HTTP con código \(statusCode)."
        case .decodingError(let error):
            return "Error al decodificar la respuesta: \(error.localizedDescription)"
        case .encodingError(let error):
            return "Error al codificar la petición: \(error.localizedDescription)"
        case .networkError(let error):
            return "Error de conexión de red: \(error.localizedDescription)"
        case .unauthorized:
            return "Acceso no autorizado."
        case .serverError(let message):
            return message
        case .unknown:
            return "Ocurrió un error desconocido."
        }
    }
}
