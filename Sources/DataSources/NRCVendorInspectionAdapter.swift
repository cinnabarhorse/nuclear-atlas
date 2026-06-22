import CoreModels
import Foundation
import ImportPipeline
import Utilities

public struct NRCVendorInspectionAdapter: DataSourceAdapter {
    public let id = "adapter:nrc-vendor-inspection"
    public let displayName = "NRC Vendor Inspection Reports"
    public let sourceKind: SourceKind = .localFile

    public init() {}

    public func fetch(configuration: AdapterConfiguration) async throws -> [RawSourceDocument] {
        if configuration.requestURL != nil {
            throw AdapterError.automatedFetchingDisabled(adapter: displayName)
        }
        guard let localFileURL = configuration.localFileURL else {
            throw AdapterError.localFileRequired
        }
        let body = try String(contentsOf: localFileURL, encoding: .utf8)
        return [RawSourceDocument(title: localFileURL.lastPathComponent, url: localFileURL, body: body)]
    }

    public func parse(_ documents: [RawSourceDocument]) throws -> [ClaimDraft] {
        var drafts: [ClaimDraft] = []
        for document in documents {
            guard let data = document.body.data(using: .utf8) else { continue }
            let rows = try CSV.parseRows(data: data)
            guard let first = rows.first else { continue }
            if first.keys.contains("report_name") && first.keys.contains("report_url") {
                drafts.append(contentsOf: try rows.map(draft(from:)))
            } else {
                drafts.append(contentsOf: try CSVImporter().importClaims(data: data, fileName: document.title))
            }
        }
        return drafts
    }

    public func normalize(_ drafts: [ClaimDraft]) throws -> [NormalizedClaim] {
        drafts.map { ClaimNormalizer().normalize($0) }
    }

    private func draft(from row: [String: String]) throws -> ClaimDraft {
        func value(_ key: String) -> String? {
            row[key].flatMap { $0.isEmpty ? nil : $0 }
        }
        guard let reportName = value("report_name") ?? value("canonical_name"),
              let reportURL = value("report_url") else {
            throw AdapterError.unsupportedDocument
        }

        let accessionNumber = value("accession_number") ?? UUID().uuidString
        let reportDate = value("report_date")
        let sourceTitle = ["NRC vendor QA inspection report: \(reportName)", reportDate.map { "(\($0))" }]
            .compactMap { $0 }
            .joined(separator: " ")
        let scope = value("scope_summary") ?? "NRC vendor inspection report metadata."

        return ClaimDraft(
            id: "draft:nrc-vendor-inspection:\(accessionNumber.lowercased())",
            subjectName: value("canonical_name") ?? reportName,
            subjectEntityID: value("entity_id"),
            predicate: .inspectedBy,
            objectName: "U.S. Nuclear Regulatory Commission",
            sourceTitle: sourceTitle,
            sourceURL: URLNormalizer.normalize(reportURL),
            publisher: "U.S. Nuclear Regulatory Commission",
            evidenceType: .regulatoryInspection,
            quote: scope,
            confidenceScore: 72
        )
    }
}
