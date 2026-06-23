import CoreModels
import Foundation
import ImportPipeline

public struct ManualASMEImportAdapter: DataSourceAdapter {
    public let id = "adapter:manual-asme"
    public let displayName = "Manual ASME Certification Import"
    public let sourceKind: SourceKind = .localFile

    public init() {}

    public func fetch(configuration: AdapterConfiguration) async throws -> [RawSourceDocument] {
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
            drafts.append(contentsOf: try CSVImporter().importClaims(data: data, fileName: document.title))
        }
        return drafts
    }

    public func normalize(_ drafts: [ClaimDraft]) throws -> [NormalizedClaim] {
        drafts.map { ClaimNormalizer().normalize($0) }
    }
}
