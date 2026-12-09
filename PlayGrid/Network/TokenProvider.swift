//
//  TokenProvider.swift
//  PlayGrid
//

import Foundation
import FirebaseAuth

protocol TokenProviderProtocol {
    func getToken(forceRefresh: Bool) async throws -> String
}

extension TokenProviderProtocol {
    func getToken() async throws -> String {
        try await getToken(forceRefresh: false)
    }
}

final class FirebaseTokenProvider: TokenProviderProtocol {
    static let shared = FirebaseTokenProvider()
    
    private init() {}
    
    func getToken(forceRefresh: Bool) async throws -> String {
        guard let user = Auth.auth().currentUser else {
            throw APIError.unauthorized
        }
        return try await user.getIDTokenResult(forcingRefresh: forceRefresh).token
    }
}

#if DEBUG
final class StaticTokenProvider: TokenProviderProtocol {
    let token: String
    
    init(token: String = "static_debug_token") {
        self.token = token
    }
    
    func getToken(forceRefresh: Bool) async throws -> String {
        return token
    }
}
#endif
