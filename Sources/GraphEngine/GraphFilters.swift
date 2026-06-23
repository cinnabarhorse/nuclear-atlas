import CoreModels
import Foundation
import Utilities

public enum GraphEdgeLimit: Int, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case automatic = 0
    case twoThousand = 2_000
    case tenThousand = 10_000
    case twentyFiveThousand = 25_000

    public var id: Int { rawValue }

    public var displayName: String {
        switch self {
        case .automatic:
            "Auto"
        case .twoThousand:
            "2k"
        case .tenThousand:
            "10k"
        case .twentyFiveThousand:
            "25k"
        }
    }

    public func resolvedLimit(hasFocus: Bool) -> Int {
        switch self {
        case .automatic:
            hasFocus ? 2_000 : 450
        case .twoThousand, .tenThousand, .twentyFiveThousand:
            rawValue
        }
    }
}

public struct GraphFilters: Codable, Hashable, Sendable {
    public var searchQuery: String
    public var selectedEntityID: String?
    public var depth: Int
    public var componentIDs: Set<String>
    public var countryCodes: Set<String>
    public var minimumConfidence: Int
    public var confidenceTiers: Set<ConfidenceTier>
    public var includeInferred: Bool
    public var publicStatuses: Set<PublicStatus>
    public var predicates: Set<RelationshipPredicate>
    public var edgeLimit: GraphEdgeLimit

    public init(
        searchQuery: String = "",
        selectedEntityID: String? = nil,
        depth: Int = 2,
        componentIDs: Set<String> = [],
        countryCodes: Set<String> = [],
        minimumConfidence: Int = 30,
        confidenceTiers: Set<ConfidenceTier> = [],
        includeInferred: Bool = false,
        publicStatuses: Set<PublicStatus> = [],
        predicates: Set<RelationshipPredicate> = [],
        edgeLimit: GraphEdgeLimit = .automatic
    ) {
        self.searchQuery = searchQuery
        self.selectedEntityID = selectedEntityID
        self.depth = depth
        self.componentIDs = componentIDs
        self.countryCodes = countryCodes
        self.minimumConfidence = minimumConfidence
        self.confidenceTiers = confidenceTiers
        self.includeInferred = includeInferred
        self.publicStatuses = publicStatuses
        self.predicates = predicates
        self.edgeLimit = edgeLimit
    }

    public var filterHash: String {
        let payload = [
            searchQuery,
            selectedEntityID ?? "",
            "\(depth)",
            componentIDs.sorted().joined(separator: "|"),
            countryCodes.sorted().joined(separator: "|"),
            "\(minimumConfidence)",
            confidenceTiers.map(\.rawValue).sorted().joined(separator: "|"),
            "\(includeInferred)",
            publicStatuses.map(\.rawValue).sorted().joined(separator: "|"),
            predicates.map(\.rawValue).sorted().joined(separator: "|"),
            "\(edgeLimit.rawValue)"
        ].joined(separator: "::")
        return Slug.stableHex(payload)
    }
}
