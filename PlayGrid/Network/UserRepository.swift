//
//  UserRepository.swift
//  PlayGrid
//

import Foundation

protocol UserRepositoryProtocol {
    func save(_ profile: UserProfile) async throws
    func fetch(userId: String) async throws -> UserProfile
}

final class UserRepository: UserRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func save(_ profile: UserProfile) async throws {
        do {
            let _: UserProfile = try await apiClient.request(UserEndpoints.updateMyProfile(profile))
        } catch let error as APIError {
            throw UserRepositoryError.saveFailed(error.localizedDescription)
        } catch {
            throw UserRepositoryError.saveFailed(error.localizedDescription)
        }
    }

    func fetch(userId: String) async throws -> UserProfile {
        do {
            return try await apiClient.request(UserEndpoints.getMyProfile)
        } catch APIError.notFound {
            throw UserRepositoryError.userNotFound
        } catch let error as APIError {
            throw UserRepositoryError.fetchFailed(error.localizedDescription)
        } catch {
            throw UserRepositoryError.fetchFailed(error.localizedDescription)
        }
    }
}
