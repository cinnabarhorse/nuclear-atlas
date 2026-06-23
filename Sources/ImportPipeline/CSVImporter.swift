import CoreModels
import Foundation
import Utilities

public enum ImportError: Error, LocalizedError, Equatable {
    case missingColumn(String)
    case invalidPredicate(String)
    case invalidEvidenceType(String)
    case invalidJSON

    public var errorDescription: String? {
        switch self {
        case let .missingColumn(column):
            "Required column '\(column)' is missing."
        case let .invalidPredicate(value):
            "Unknown relationship predicate '\(value)'."
        case let .invalidEvidenceType(value):
            "Unknown evidence type '\(value)'."
        case .invalidJSON:
            "JSON import must contain an array of claim drafts or an object with a 'claims' array."
        }
    }
}

public struct CSVImporter: Sendable {
    public init() {}

    public func importClaims(data: Data, fileName: String = "claims.csv") throws -> [ClaimDraft] {
        let rows = try CSV.parseRows(data: data)
        return try rows.enumerated().map { index, row in
            try draft(from: row, index: index)
        }
    }

    private func draft(from row: [String: String], index: Int) throws -> ClaimDraft {
        func required(_ key: String) throws -> String {
            guard let value = row[key], !value.isEmpty else {
                throw ImportError.missingColumn(key)
            }
            return value
        }

        let subject = try required("subject_name")
        let predicateValue = try required("predicate")
        guard let predicate = RelationshipPredicate(rawValue: predicateValue) else {
            throw ImportError.invalidPredicate(predicateValue)
        }

        let evidenceTypeValue = row["evidence_type"].flatMap { $0.isEmpty ? nil : $0 } ?? EvidenceType.genericArticle.rawValue
        guard let evidenceType = EvidenceType(rawValue: evidenceTypeValue) else {
            throw ImportError.invalidEvidenceType(evidenceTypeValue)
        }

        return ClaimDraft(
            id: row["id"].flatMap { $0.isEmpty ? nil : $0 } ?? "draft:\(index + 1)",
            subjectName: subject,
            subjectEntityID: row["subject_entity_id"].flatMap { $0.isEmpty ? nil : $0 },
            predicate: predicate,
            objectName: row["object_name"].flatMap { $0.isEmpty ? nil : $0 },
            objectEntityID: row["object_entity_id"].flatMap { $0.isEmpty ? nil : $0 },
            componentName: row["component_name"].flatMap { $0.isEmpty ? nil : $0 },
            componentID: row["component_id"].flatMap { $0.isEmpty ? nil : $0 },
            certificationName: row["certification_name"].flatMap { $0.isEmpty ? nil : $0 },
            certificationID: row["certification_id"].flatMap { $0.isEmpty ? nil : $0 },
            sourceTitle: row["source_title"].flatMap { $0.isEmpty ? nil : $0 } ?? "Imported source",
            sourceURL: row["source_url"].flatMap(URLNormalizer.normalize),
            publisher: row["publisher"].flatMap { $0.isEmpty ? nil : $0 } ?? "Unknown publisher",
            evidenceType: evidenceType,
            quote: row["quote"].flatMap { $0.isEmpty ? nil : $0 },
            confidenceScore: row["confidence_score"].flatMap(Int.init)
        )
    }
}
