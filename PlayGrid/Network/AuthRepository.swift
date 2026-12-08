import Foundation
#if canImport(FirebaseAuth)
import FirebaseAuth
#elseif canImport(Firebase)
import Firebase
#endif

public struct User {
    public let uid: String
    public let email: String?
    public let displayName: String?
    
    public init(uid: String, email: String?, displayName: String? = nil) {
        self.uid = uid
        self.email = email
        self.displayName = displayName
    }
}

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

public protocol FirebaseAuthRepositoryProtocol {
    var currentUser: User? { get }
    func signIn(email: String, password: String) async throws -> User
    func signUp(email: String, password: String) async throws -> User
    func signOut() throws
}

public final class FirebaseAuthRepository: FirebaseAuthRepositoryProtocol {
    
    public init() {}
    
    public var currentUser: User? {
        #if canImport(FirebaseAuth) || canImport(Firebase)
        guard let firUser = Auth.auth().currentUser else { return nil }
        return User(uid: firUser.uid, email: firUser.email, displayName: firUser.displayName)
        #else
        return nil
        #endif
    }
    
    public func signIn(email: String, password: String) async throws -> User {
        #if canImport(FirebaseAuth) || canImport(Firebase)
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            return User(uid: result.user.uid, email: result.user.email, displayName: result.user.displayName)
        } catch {
            throw mapError(error)
        }
        #else
        if email.contains("@") && password.count >= 8 {
            return User(uid: "mock_uid_123", email: email, displayName: "Usuario Demo")
        } else {
            throw AuthError.invalidCredentials
        }
        #endif
    }
    
    public func signUp(email: String, password: String) async throws -> User {
        #if canImport(FirebaseAuth) || canImport(Firebase)
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            return User(uid: result.user.uid, email: result.user.email, displayName: result.user.displayName)
        } catch {
            throw mapError(error)
        }
        #else
        if email.contains("@") && password.count >= 8 {
            return User(uid: "mock_uid_new", email: email)
        } else {
            throw AuthError.emailAlreadyInUse
        }
        #endif
    }
    
    public func signOut() throws {
        #if canImport(FirebaseAuth) || canImport(Firebase)
        try Auth.auth().signOut()
        #endif
    }
    
    #if canImport(FirebaseAuth) || canImport(Firebase)
    private func mapError(_ error: Error) -> AuthError {
        let nsError = error as NSError
        if nsError.domain == AuthErrorDomain {
            guard let errorCode = AuthErrorCode(rawValue: nsError.code) else {
                return .unknown(error.localizedDescription)
            }
            switch errorCode {
            case .invalidEmail, .wrongPassword, .userNotFound, .invalidCredential:
                return .invalidCredentials
            case .emailAlreadyInUse:
                return .emailAlreadyInUse
            case .networkError:
                return .network
            default:
                return .unknown(error.localizedDescription)
            }
        }
        return .unknown(error.localizedDescription)
    }
    #endif
}
