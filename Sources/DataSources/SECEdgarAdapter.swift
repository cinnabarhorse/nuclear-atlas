import CoreModels
import Foundation
import ImportPipeline

public struct SECEdgarCompanyMetadata: Codable, Hashable, Sendable {
    public var cik: String
    public var name: String
    public var ticker: String?
    public var exchange: String?

    public init(cik: String, name: String, ticker: String? = nil, exchange: String? = nil) {
        self.cik = cik
        self.name = name
        self.ticker = ticker
        self.exchange = exchange
    }
}

public struct SECEdgarAdapter: DataSourceAdapter {
    public let id = "adapter:sec-edgar"
    public let displayName = "SEC EDGAR Company Metadata"
    public let sourceKind: SourceKind = .publicWeb

    public init() {}

    public func fetch(configuration: AdapterConfiguration) async throws -> [RawSourceDocument] {
        throw AdapterError.automatedFetchingDisabled(adapter: displayName)
    }

    public func parse(_ documents: [RawSourceDocument]) throws -> [ClaimDraft] {
        []
    }

    public func normalize(_ drafts: [ClaimDraft]) throws -> [NormalizedClaim] {
        drafts.map { ClaimNormalizer().normalize($0) }
    }
}
