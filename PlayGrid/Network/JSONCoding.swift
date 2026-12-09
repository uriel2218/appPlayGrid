//
//  JSONCoding.swift
//  PlayGrid
//

import Foundation

extension JSONEncoder {
    static let playGrid: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }()
    
    static var PlayGrid: JSONEncoder { .playGrid }
}

extension JSONDecoder {
    static let playGrid: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()
    
    static var PlayGrid: JSONDecoder { .playGrid }
}

struct EmptyResponse: Decodable, Equatable {
    init() {}
    init(from decoder: Decoder) throws {}
}

struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    
    init<T: Encodable>(_ value: T) {
        _encode = value.encode
    }
    
    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
