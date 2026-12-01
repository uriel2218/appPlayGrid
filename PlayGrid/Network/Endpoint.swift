import Foundation
import Firebase

protocol Endpoint {
    associatedtype Response: Decodable
    var path: String { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem]? { get }
    var body: (any Encodable)? { get }
    var requiereAuth: Bool { get }
}

extension Endpoint {
    var queryItems: [URLQueryItem]? { nil }
    var body: (any Encodable)? { nil }
    var requiereAuth: Bool { true }
    
}
