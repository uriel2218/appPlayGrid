//
//  TransactionEndpoints.swift
//  PlayGrid
//

import Foundation

enum TransactionEndpoint: Endpoint {
    case createTransaction(TransactionRequest)
    case getTransactions
    
    var path: String {
        return "/transaction"
    }
    
    var method: HTTPMethod {
        switch self {
        case .createTransaction: return .POST
        case .getTransactions: return .GET
        }
    }
    
    var body: Encodable? {
        switch self {
        case .createTransaction(let req): return req
        case .getTransactions: return nil
        }
    }
    
    var requiresAuth: Bool { true }
}

protocol TransactionRepositoryProtocol {
    func createTransaction(toBeneficiaryId: String, amount: Int, description: String) async throws -> Transaction
    func fetchTransactions() async throws -> [Transaction]
}

final class TransactionRepository: TransactionRepositoryProtocol {
    private let client: APIClientProtocol
    
    init(client: APIClientProtocol = APIClient()) {
        self.client = client
    }
    
    func createTransaction(toBeneficiaryId: String, amount: Int, description: String) async throws -> Transaction {
        let req = TransactionRequest(toBeneficiaryId: toBeneficiaryId, amount: amount, description: description)
        return try await client.request(TransactionEndpoint.createTransaction(req))
    }
    
    func fetchTransactions() async throws -> [Transaction] {
        try await client.request(TransactionEndpoint.getTransactions)
    }
}
