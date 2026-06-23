import CoreModels
import Foundation

public struct SourceAdapterDescriptor: Identifiable, Hashable, Sendable {
    public var id: String
    public var displayName: String
    public var sourceKind: SourceKind
    public var acceptedExtensions: [String]
    public var summary: String

    public init(
        id: String,
        displayName: String,
        sourceKind: SourceKind,
        acceptedExtensions: [String],
        summary: String
    ) {
        self.id = id
        self.displayName = displayName
        self.sourceKind = sourceKind
        self.acceptedExtensions = acceptedExtensions
        self.summary = summary
    }
}

public enum SourceAdapterRegistry {
    public static let adapters: [SourceAdapterDescriptor] = [
        SourceAdapterDescriptor(
            id: "adapter:manual-ans",
            displayName: "Manual ANS Buyers Guide Import",
            sourceKind: .localFile,
            acceptedExtensions: ["csv"],
            summary: "Reviewable local CSV claim drafts for ANS supplier/category rows."
        ),
        SourceAdapterDescriptor(
            id: "adapter:manual-asme",
            displayName: "Manual ASME Certification Import",
            sourceKind: .localFile,
            acceptedExtensions: ["csv"],
            summary: "Reviewable local CSV claim drafts for ASME certificate metadata."
        ),
        SourceAdapterDescriptor(
            id: "adapter:nrc-vendor-inspection",
            displayName: "NRC Vendor Inspection Reports",
            sourceKind: .localFile,
            acceptedExtensions: ["csv"],
            summary: "Local NRC vendor-inspection metadata CSVs into regulator-backed inspection claims."
        ),
        SourceAdapterDescriptor(
            id: "adapter:sec-edgar",
            displayName: "SEC EDGAR Company Metadata",
            sourceKind: .localFile,
            acceptedExtensions: ["json"],
            summary: "Local SEC company_tickers_exchange JSON into public issuer/security metadata claims."
        ),
        SourceAdapterDescriptor(
            id: "adapter:local-saved-document",
            displayName: "Local Saved HTML/PDF Metadata",
            sourceKind: .localFile,
            acceptedExtensions: ["html", "htm", "pdf", "txt"],
            summary: "Saved public source documents into source-document mention claims for human review."
        )
    ]
}
