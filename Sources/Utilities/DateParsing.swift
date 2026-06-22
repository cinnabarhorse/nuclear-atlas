import Foundation

public enum DateParsing {
    private static let utcTimeZone = TimeZone(secondsFromGMT: 0)!

    private static let utcCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = utcTimeZone
        return calendar
    }()

    public static func parse(_ value: String?) -> Date? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }
        let parts = value.split(separator: "-", omittingEmptySubsequences: false)
        if value.count == 10,
           parts.count == 3,
           parts[0].count == 4,
           parts[1].count == 2,
           parts[2].count == 2,
           let year = Int(parts[0]),
           let month = Int(parts[1]),
           let day = Int(parts[2]) {
            return DateComponents(
                calendar: utcCalendar,
                timeZone: utcTimeZone,
                year: year,
                month: month,
                day: day
            ).date
        }
        return ISO8601DateFormatter().date(from: value)
    }

    public static func date(_ value: String) -> Date? {
        parse(value)
    }

    public static func string(_ date: Date?) -> String? {
        guard let date else { return nil }
        return requiredString(date)
    }

    public static func requiredString(_ date: Date) -> String {
        let components = utcCalendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }
}
