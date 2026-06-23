import Foundation

public enum CSVError: Error, LocalizedError, Equatable {
    case invalidEncoding
    case missingHeader
    case inconsistentColumnCount(row: Int, expected: Int, actual: Int)

    public var errorDescription: String? {
        switch self {
        case .invalidEncoding:
            "The file is not valid UTF-8."
        case .missingHeader:
            "The CSV file is missing a header row."
        case let .inconsistentColumnCount(row, expected, actual):
            "Row \(row) has \(actual) columns, expected \(expected)."
        }
    }
}

public enum CSV {
    public static func parseRows(data: Data) throws -> [[String: String]] {
        guard let text = String(data: data, encoding: .utf8) else {
            throw CSVError.invalidEncoding
        }
        return try parseRows(text)
    }

    public static func parseRows(_ text: String) throws -> [[String: String]] {
        let rows = parseRawRows(text)
            .filter { row in row.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } }

        guard let header = rows.first else {
            throw CSVError.missingHeader
        }
        let normalizedHeader = header.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        var result: [[String: String]] = []
        for (index, row) in rows.dropFirst().enumerated() {
            guard row.count == normalizedHeader.count else {
                throw CSVError.inconsistentColumnCount(row: index + 2, expected: normalizedHeader.count, actual: row.count)
            }
            var object: [String: String] = [:]
            for (key, value) in zip(normalizedHeader, row) {
                object[key] = value.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            result.append(object)
        }
        return result
    }

    public static func encode(rows: [[String: String]], headers: [String]) -> String {
        var lines = [headers.map(escape).joined(separator: ",")]
        for row in rows {
            lines.append(headers.map { escape(row[$0] ?? "") }.joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func parseRawRows(_ text: String) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var inQuotes = false
        var iterator = text.makeIterator()

        while let character = iterator.next() {
            switch character {
            case "\"":
                if inQuotes {
                    var lookahead = iterator
                    if lookahead.next() == "\"" {
                        _ = iterator.next()
                        field.append("\"")
                    } else {
                        inQuotes = false
                    }
                } else {
                    inQuotes = true
                }
            case "," where !inQuotes:
                row.append(field)
                field.removeAll(keepingCapacity: true)
            case "\n" where !inQuotes:
                row.append(field)
                rows.append(row)
                row.removeAll(keepingCapacity: true)
                field.removeAll(keepingCapacity: true)
            case "\r":
                continue
            default:
                field.append(character)
            }
        }

        if !field.isEmpty || !row.isEmpty {
            row.append(field)
            rows.append(row)
        }

        return rows
    }

    private static func escape(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return value
    }
}
