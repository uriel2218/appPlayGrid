//
//  BeneficiaryEndpoints.swift
//  PlayGrid
//

import Foundation

enum BeneficiaryEndpoint: Endpoint {
    case getAll
    case create(BeneficiaryInput)
    case update(id: String, BeneficiaryInput)
    case delete(id: String)
    
    var path: String {
        switch self {
        case .getAll, .create:
            return "/beneficiaries"
        case .update(let id, _), .delete(let id):
            let escapedId = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
            return "/beneficiaries/\(escapedId)"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getAll: return .GET
        case .create: return .POST
        case .update: return .PUT
        case .delete: return .DELETE
        }
    }
    
    var body: Encodable? {
        switch self {
        case .create(let input), .update(_, let input):
            return input
        default:
            return nil
        }
    }
    
    var requiresAuth: Bool { true }
}

protocol BeneficiaryRepositoryProtocol {
    func fetchBeneficiaries() async throws -> [Beneficiary]
    func createBeneficiary(_ input: BeneficiaryInput) async throws -> Beneficiary
    func updateBeneficiary(id: String, input: BeneficiaryInput) async throws -> Beneficiary
    func deleteBeneficiary(id: String) async throws -> DeleteResult
}

final class BeneficiaryRepository: BeneficiaryRepositoryProtocol {
    private let client: APIClientProtocol
    
    init(client: APIClientProtocol = APIClient()) {
        self.client = client
    }
    
    func fetchBeneficiaries() async throws -> [Beneficiary] {
        try await client.request(BeneficiaryEndpoint.getAll)
    }
    
    func createBeneficiary(_ input: BeneficiaryInput) async throws -> Beneficiary {
        try await client.request(BeneficiaryEndpoint.create(input))
    }
    
    func updateBeneficiary(id: String, input: BeneficiaryInput) async throws -> Beneficiary {
        do {
            return try await client.request(BeneficiaryEndpoint.update(id: id, input))
        } catch let error as APIError {
            if error == .notFound {
                throw APIError.beneficiaryNotFound
            }
            throw error
        }
    }
    
    func deleteBeneficiary(id: String) async throws -> DeleteResult {
        do {
            return try await client.request(BeneficiaryEndpoint.delete(id: id))
        } catch let error as APIError {
            if error == .notFound {
                throw APIError.beneficiaryNotFound
            }
            throw error
        }
    }
}
