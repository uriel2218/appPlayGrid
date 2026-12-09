//
//  GameRepository.swift
//  PlayGrid
//

import Foundation

protocol GameRepository {
    func fetchGames() async throws -> [Game]
}

final class RemoteGameRepository: GameRepository {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchGames() async throws -> [Game] {
        try await apiClient.request(GameEndpoints.list)
    }
}
