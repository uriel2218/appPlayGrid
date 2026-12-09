//
//  OrderEndpoints.swift
//  PlayGrid
//

import Foundation

enum OrderEndpoints: Endpoint {
    case list
    case create(CreateOrderRequest)

    var path: String {
        "/orders"
    }

    var method: HTTPMethod {
        switch self {
        case .list: return .GET
        case .create: return .POST
        }
    }

    var body: Encodable? {
        switch self {
        case .list: return nil
        case .create(let request): return request
        }
    }

    var requiresAuth: Bool {
        true
    }
}

protocol OrderRepositoryProtocol {
    func fetchOrders() async throws -> [Order]
    func createOrder(gameIds: [String]) async throws -> Order
}

final class OrderRepository: OrderRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchOrders() async throws -> [Order] {
        try await apiClient.request(OrderEndpoints.list)
    }

    func createOrder(gameIds: [String]) async throws -> Order {
        let request = CreateOrderRequest(gameIds: gameIds)
        return try await apiClient.request(OrderEndpoints.create(request))
    }
}
