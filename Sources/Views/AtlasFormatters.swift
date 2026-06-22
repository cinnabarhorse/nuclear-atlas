import Foundation

enum AtlasFormatters {
    static func marketCap(_ value: Int?) -> String {
        guard let value else { return "Unknown" }
        let amount = Double(value)
        if amount >= 1_000_000_000_000 {
            return String(format: "$%.1fT", amount / 1_000_000_000_000)
        }
        if amount >= 1_000_000_000 {
            return String(format: "$%.1fB", amount / 1_000_000_000)
        }
        if amount >= 1_000_000 {
            return String(format: "$%.0fM", amount / 1_000_000)
        }
        return "$\(value)"
    }
}
