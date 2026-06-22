import CoreGraphics
import CoreModels
import Foundation

public struct GraphPosition: Codable, Hashable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public var cgPoint: CGPoint {
        CGPoint(x: x, y: y)
    }
}

public struct GraphNode: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var label: String
    public var type: EntityType
    public var publicStatus: PublicStatus
    public var countryCode: String?
    public var position: GraphPosition
    public var degree: Int
    public var isSelected: Bool
    public var isHighlighted: Bool

    public init(
        id: String,
        label: String,
        type: EntityType,
        publicStatus: PublicStatus = .unknown,
        countryCode: String? = nil,
        position: GraphPosition = GraphPosition(x: 0, y: 0),
        degree: Int = 0,
        isSelected: Bool = false,
        isHighlighted: Bool = false
    ) {
        self.id = id
        self.label = label
        self.type = type
        self.publicStatus = publicStatus
        self.countryCode = countryCode
        self.position = position
        self.degree = degree
        self.isSelected = isSelected
        self.isHighlighted = isHighlighted
    }
}

public struct GraphEdge: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var sourceID: String
    public var targetID: String
    public var predicate: RelationshipPredicate
    public var confidenceScore: Int
    public var confidenceTier: ConfidenceTier
    public var sourceCount: Int
    public var sourceTitles: [String]
    public var isInferred: Bool
    public var hasUnsupportedDemoWarning: Bool

    public init(
        id: String,
        sourceID: String,
        targetID: String,
        predicate: RelationshipPredicate,
        confidenceScore: Int,
        confidenceTier: ConfidenceTier? = nil,
        sourceCount: Int = 0,
        sourceTitles: [String] = [],
        isInferred: Bool = false,
        hasUnsupportedDemoWarning: Bool = false
    ) {
        self.id = id
        self.sourceID = sourceID
        self.targetID = targetID
        self.predicate = predicate
        self.confidenceScore = confidenceScore
        self.confidenceTier = confidenceTier ?? ConfidenceTier(score: confidenceScore)
        self.sourceCount = sourceCount
        self.sourceTitles = sourceTitles
        self.isInferred = isInferred
        self.hasUnsupportedDemoWarning = hasUnsupportedDemoWarning
    }
}

public struct GraphSnapshot: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var nodes: [GraphNode]
    public var edges: [GraphEdge]
    public var stats: GraphStats
    public var generatedAt: Date

    public init(
        id: String = UUID().uuidString,
        nodes: [GraphNode] = [],
        edges: [GraphEdge] = [],
        stats: GraphStats = GraphStats(),
        generatedAt: Date = Date()
    ) {
        self.id = id
        self.nodes = nodes
        self.edges = edges
        self.stats = stats
        self.generatedAt = generatedAt
    }

    public static let empty = GraphSnapshot()
}

public struct GraphStats: Codable, Hashable, Sendable {
    public var nodeCount: Int
    public var edgeCount: Int
    public var hiddenCount: Int

    public init(nodeCount: Int = 0, edgeCount: Int = 0, hiddenCount: Int = 0) {
        self.nodeCount = nodeCount
        self.edgeCount = edgeCount
        self.hiddenCount = hiddenCount
    }
}
