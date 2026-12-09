//
//  Account.swift
//  PlayGrid
//

import Foundation

struct Account: Decodable, Equatable {
    let id: String
    let ownerId: String
    let accountNumber: String
    let balance: Int
    let createdAt: String?
}

struct FundRequest: Encodable, Equatable {
    let amount: Int
}
