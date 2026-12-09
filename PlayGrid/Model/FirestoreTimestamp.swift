//
//  FirestoreTimestamp.swift
//  PlayGrid
//

import Foundation

struct FirestoreTimestamp: Decodable, Equatable {
    let seconds: Int64
    let nanoseconds: Int64
    
    enum CodingKeys: String, CodingKey {
        case seconds = "_seconds"
        case nanoseconds = "_nanoseconds"
    }
    
    var date: Date {
        Date(timeIntervalSince1970: TimeInterval(seconds) + TimeInterval(nanoseconds) / 1_000_000_000.0)
    }
}
