//
//  AccountEndpoints.swift
//  PlayGrid
//

import Foundation

enum AccountEndpoint: Endpoint {
    case createAccount
    case getAccount
    case fundAccount(amount: Int)
    
    var path: String {
        switch self {
        case .createAccount, .getAccount, .fundAccount:
            return "/account"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .createAccount: return .POST
        case .getAccount: return .GET
        case .fundAccount: return .PUT
        }
    }
    
    var body: Encodable? {
        switch self {
        case .fundAccount(let amount):
            return FundRequest(amount: amount)
        default:
            return nil
        }
    }
    
    var requiresAuth: Bool { true }
}

protocol AccountRepositoryProtocol {
    func getAccount() async throws -> Account
    func createAccount() async throws -> Account
    func fundAccount(amount: Int) async throws -> Account
    func fetchOrCreateAccount() async throws -> Account
}

final class AccountRepository: AccountRepositoryProtocol {
    private let client: APIClientProtocol
    
    init(client: APIClientProtocol = APIClient()) {
        self.client = client
    }
    
    func getAccount() async throws -> Account {
        try await client.request(AccountEndpoint.getAccount)
    }
    
    func createAccount() async throws -> Account {
        try await client.request(AccountEndpoint.createAccount)
    }
    
    func fundAccount(amount: Int) async throws -> Account {
        try await client.request(AccountEndpoint.fundAccount(amount: amount))
    }
    
    func fetchOrCreateAccount() async throws -> Account {
        do {
            return try await getAccount()
        } catch let error as APIError {
            if error == .notFound || error == .noAccount {
                do {
                    return try await createAccount()
                } catch let createError as APIError {
                    if createError == .accountExists {
                        return try await getAccount()
                    }
                    throw createError
                }
            }
            throw error
        }
    }
}
