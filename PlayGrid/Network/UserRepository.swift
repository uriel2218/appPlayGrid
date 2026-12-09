//
//  UserRepository.swift
//  PlayGrid
//

import Foundation
import FirebaseFirestore

protocol UserRepositoryProtocol {
    func save(_ profile: UserProfile) async throws
    func fetch(userId: String) async throws -> UserProfile
}

final class UserRepository: UserRepositoryProtocol {
    private let db: Firestore
    
    init(db: Firestore = Firestore.firestore()) {
        self.db = db
    }
    
    func save(_ profile: UserProfile) async throws {
        let encoder = JSONEncoder.playGrid
        do {
            let data = try encoder.encode(profile)
            guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw UserRepositoryError.saveFailed("No se pudo convertir el perfil a diccionario.")
            }
            try await db.collection("users").document(profile.id).setData(dict)
        } catch let error as UserRepositoryError {
            throw error
        } catch {
            throw UserRepositoryError.saveFailed(error.localizedDescription)
        }
    }
    
    func fetch(userId: String) async throws -> UserProfile {
        do {
            let snapshot = try await db.collection("users").document(userId).getDocument()
            guard snapshot.exists, let data = snapshot.data() else {
                throw UserRepositoryError.userNotFound
            }
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let decoder = JSONDecoder.playGrid
            return try decoder.decode(UserProfile.self, from: jsonData)
        } catch let error as UserRepositoryError {
            throw error
        } catch {
            throw UserRepositoryError.fetchFailed(error.localizedDescription)
        }
    }
}
