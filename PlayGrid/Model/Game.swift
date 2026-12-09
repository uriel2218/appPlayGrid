//
//  Game.swift
//  PlayGrid
//

import Foundation

enum Platform: String, CaseIterable {
    case playStation = "PS5"
    case xbox = "Xbox"
    case nintendoSwitch = "Switch"
    case pc = "PC"
}

enum Genre: String, CaseIterable {
    case action = "Acción"
    case adventure = "Aventura"
    case sports = "Deportes"
    case racing = "Carreras"
    case rpg = "RPG"
    case strategy = "Estrategia"
}

enum GameCategory: Hashable {
    case all
    case genre(Genre)

    var title: String {
        switch self {
        case .all: return "Todos"
        case .genre(let genre): return genre.rawValue
        }
    }
}

struct Game: Hashable {
    let id: String
    let title: String
    let platform: Platform
    let genre: Genre
    let price: Double
    let discountPercent: Int?
    let rating: Double
    let symbolName: String
    let isFeatured: Bool
    let summary: String

    var finalPrice: Double {
        guard let discountPercent else { return price }
        return price * Double(100 - discountPercent) / 100
    }

    var formattedPrice: String { Game.format(finalPrice) }
    var formattedOriginalPrice: String { Game.format(price) }
    var formattedRating: String { String(format: "%.1f", rating) }

    static func format(_ amount: Double) -> String {
        priceFormatter.string(from: NSNumber(value: amount)) ?? "$\(Int(amount))"
    }

    private static let priceFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "es_MX")
        formatter.currencyCode = "MXN"
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
