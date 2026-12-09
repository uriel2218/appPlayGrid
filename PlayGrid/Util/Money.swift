//
//  Money.swift
//  PlayGrid
//

import Foundation

struct Money {
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "es_MX")
        f.currencyCode = "MXN"
        return f
    }()

    static func formatted(cents: Int) -> String {
        let decimal = Decimal(cents) / 100
        return formatter.string(from: decimal as NSDecimalNumber) ?? "$\(decimal)"
    }

    static func formatted(cents: Int, isIncoming: Bool) -> String {
        let baseFormatted = formatted(cents: cents)
        let prefix = isIncoming ? "+ " : "- "
        return "\(prefix)\(baseFormatted)"
    }

    static func cents(from text: String) -> Int? {
        let cleanedText = text.replacingOccurrences(of: "$", with: "")
                              .replacingOccurrences(of: ",", with: "")
                              .trimmingCharacters(in: .whitespaces)
        guard let decimal = Decimal(string: cleanedText, locale: Locale(identifier: "es_MX")) ?? Decimal(string: cleanedText) else {
            return nil
        }
        let centsDecimal = decimal * 100
        return NSDecimalNumber(decimal: centsDecimal).intValue
    }
}
