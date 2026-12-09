//
//  Transaction.swift
//  PlayGrid
//

import Foundation

enum TransactionDirection: String, Codable, Equatable {
    case `in` = "in"
    case `out` = "out"
}

struct TransactionRequest: Encodable, Equatable {
    let toBeneficiaryId: String
    let amount: Int
    let description: String
}

struct Transaction: Decodable, Equatable {
    let id: String
    let amount: Int
    let description: String
    let direction: TransactionDirection
    let timestamp: String?
    let createdAt: String?
    
    var isIncoming: Bool {
        direction == .in
    }
}
