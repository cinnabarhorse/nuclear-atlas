import CoreModels
import Foundation

public protocol DataSourceAdapter: Sendable {
    var id: String { get }
    var displayName: String { get }
    var sourceKind: SourceKind { get }

    func fetch(configuration: AdapterConfiguration) async throws -> [RawSourceDocument]
    func parse(_ documents: [RawSourceDocument]) throws -> [ClaimDraft]
    func normalize(_ drafts: [ClaimDraft]) throws -> [NormalizedClaim]
}

public enum AdapterError: Error, LocalizedError, Equatable {
    case automatedFetchingDisabled(adapter: String)
    case localFileRequired
    case unsupportedDocument

    public var errorDescription: String? {
        switch self {
        case let .automatedFetchingDisabled(adapter):
            "\(adapter) does not perform automated scraping in v0.1. Import a local public file instead."
        case .localFileRequired:
            "This adapter requires a local file."
        case .unsupportedDocument:
            "The adapter could not parse the document."
        }
    }
}
