import Foundation

public enum DateParsing {
    private static func makeDayFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }

    public static func parse(_ value: String?) -> Date? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }
        if let date = makeDayFormatter().date(from: value) {
            return date
        }
        return ISO8601DateFormatter().date(from: value)
    }

    public static func date(_ value: String) -> Date? {
        parse(value)
    }

    public static func string(_ date: Date?) -> String? {
        guard let date else { return nil }
        return makeDayFormatter().string(from: date)
    }

    public static func requiredString(_ date: Date) -> String {
        makeDayFormatter().string(from: date)
    }
}
