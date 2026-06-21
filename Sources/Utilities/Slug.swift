import CoreModels
import Foundation

public enum Slug {
    public static func make(_ value: String) -> String {
        let folded = value
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()

        var pieces: [String] = []
        var current = ""
        for scalar in folded.unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                current.unicodeScalars.append(scalar)
            } else if !current.isEmpty {
                pieces.append(current)
                current.removeAll(keepingCapacity: true)
            }
        }
        if !current.isEmpty {
            pieces.append(current)
        }
        return pieces.joined(separator: "-")
    }

    public static func entityID(name: String, type: EntityType = .company) -> String {
        "\(type.rawValue):\(make(name))"
    }

    public static func componentID(name: String) -> String {
        "component:\(make(name))"
    }

    public static func certificationID(name: String) -> String {
        "certification:\(make(name))"
    }

    public static func sourceID(title: String, url: URL?) -> String {
        if let url {
            return "source:\(stableHex(url.absoluteString))"
        }
        return "source:\(make(title))"
    }

    public static func relationshipID(subjectID: String, predicate: RelationshipPredicate, objectID: String?, sourceID: String) -> String {
        "rel:\(stableHex([subjectID, predicate.rawValue, objectID ?? "text", sourceID].joined(separator: "|")))"
    }

    public static func evidenceID(relationshipID: String, sourceID: String) -> String {
        "evidence:\(stableHex("\(relationshipID)|\(sourceID)"))"
    }

    public static func watchlistID(entityID: String) -> String {
        "watch:\(stableHex(entityID))"
    }

    public static func stableHash(_ value: String) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in value.utf8 {
            hash ^= UInt64(byte)
            hash &*= 0x100000001b3
        }
        return hash
    }

    public static func stableHex(_ value: String) -> String {
        String(stableHash(value), radix: 16)
    }
}
