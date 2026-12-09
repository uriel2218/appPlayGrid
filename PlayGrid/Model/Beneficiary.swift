//
//  Beneficiary.swift
//  PlayGrid
//

import Foundation

struct BeneficiaryInput: Codable, Equatable {
    let name: String
    let lastName: String
    let accountNumber: String
    let bankName: String?
    let alias: String?
    
    init(name: String, lastName: String, accountNumber: String, bankName: String? = nil, alias: String? = nil) {
        self.name = name
        self.lastName = lastName
        self.accountNumber = accountNumber
        self.bankName = bankName
        self.alias = alias
    }
}

struct Beneficiary: Codable, Equatable {
    let id: String
    let name: String
    let lastName: String
    let accountNumber: String
    let bankName: String?
    let alias: String?
    
    var fullName: String {
        "\(name) \(lastName)".trimmingCharacters(in: .whitespaces)
    }
    
    var input: BeneficiaryInput {
        BeneficiaryInput(name: name, lastName: lastName, accountNumber: accountNumber, bankName: bankName, alias: alias)
    }
}

struct DeleteResult: Decodable, Equatable {
    let success: Bool
    let message: String?
}
