//
//  CurrencyFormatter.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import Foundation


enum CurrencyFormatter {
    
    /// Returns e.g. "Rs. 5,000" or "Rs. 5,000.50"
    static func format(_ value: Double, showDecimals: Bool = false) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = showDecimals ? 2 : 0
        f.minimumFractionDigits = 0
        f.locale = Locale(identifier: "en_US")
        let num = f.string(from: NSNumber(value: value)) ?? "0"
        return "Rs. \(num)"
    }
    
    /// For signed net values: "+Rs. 5,000" or "-Rs. 5,000"
    static func formatSigned(_ value: Double, showDecimals: Bool = false) -> String {
        let sign = value >= 0 ? "+" : "-"
        return "\(sign)\(format(abs(value), showDecimals: showDecimals))"
    }
}
