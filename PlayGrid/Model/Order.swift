//
//  Order.swift
//  PlayGrid
//

import Foundation

nonisolated struct CreateOrderRequest: Encodable, Sendable {
    let gameIds: [String]
}

nonisolated struct OrderItem: Codable, Hashable, Sendable {
    let gameId: String
    let title: String
    let platform: String
    let price: Double
    let discountPercent: Int?
    let finalPrice: Double
}

nonisolated struct Order: Codable, Hashable, Sendable {
    let id: String
    let orderNumber: String
    let userId: String
    let userEmail: String
    let items: [OrderItem]
    let subtotal: Double
    let savings: Double
    let total: Double
    let status: String
    let createdAt: String
}
