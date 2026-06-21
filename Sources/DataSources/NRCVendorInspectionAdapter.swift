import CoreModels
import Foundation
import ImportPipeline

public struct NRCVendorInspectionAdapter: DataSourceAdapter {
    public let id = "adapter:nrc-vendor-inspection"
    public let displayName = "NRC Vendor Inspection Reports"
    public let sourceKind: SourceKind = .localFile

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
