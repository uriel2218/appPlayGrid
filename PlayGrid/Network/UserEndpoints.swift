//
//  UserEndpoints.swift
//  PlayGrid
//

import Foundation

enum UserEndpoints: Endpoint {
    case getMyProfile
    case updateMyProfile(UserProfile)

    var path: String {
        "/users/me"
    }

    var method: HTTPMethod {
        switch self {
        case .getMyProfile: return .GET
        case .updateMyProfile: return .PUT
        }
    }

    var body: Encodable? {
        switch self {
        case .getMyProfile: return nil
        case .updateMyProfile(let profile): return profile
        }
    }

    var requiresAuth: Bool {
        true
    }
}
