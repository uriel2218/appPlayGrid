//
//  GameEndpoints.swift
//  PlayGrid
//

import Foundation

enum GameEndpoints: Endpoint {
    case list
    case detail(id: String)

    var path: String {
        switch self {
        case .list:
            return "/games"
        case .detail(let id):
            let escaped = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
            return "/games/\(escaped)"
        }
    }

    var method: HTTPMethod {
        .GET
    }

    var requiresAuth: Bool {
        false
    }
}
