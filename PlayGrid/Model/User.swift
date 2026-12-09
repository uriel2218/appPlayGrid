//
//  User.swift
//  PlayGrid
//

import Foundation

public struct User: Codable, Equatable {
    public let uid: String
    public let email: String?
    public let displayName: String?

    public var id: String { uid }

    public init(uid: String, email: String?, displayName: String? = nil) {
        self.uid = uid
        self.email = email
        self.displayName = displayName
    }
}
