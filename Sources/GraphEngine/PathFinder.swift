import CoreModels
import Foundation

public struct GraphPath: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var nodeIDs: [String]
    public var edgeIDs: [String]
    public var minimumConfidence: Int

    public init(nodeIDs: [String], edgeIDs: [String], minimumConfidence: Int) {
        self.id = (nodeIDs + edgeIDs).joined(separator: "->")
        self.nodeIDs = nodeIDs
        self.edgeIDs = edgeIDs
        self.minimumConfidence = minimumConfidence
    }
}

public struct PathFinder: Sendable {
    public init() {}

    public func findPaths(
        in snapshot: GraphSnapshot,
        startID: String,
        endID: String,
        minimumConfidence: Int = 0,
        allowedPredicates: Set<RelationshipPredicate> = [],
        maxLength: Int = 6,
        maxPaths: Int = 3
    ) -> [GraphPath] {
        guard startID != endID else {
            return [GraphPath(nodeIDs: [startID], edgeIDs: [], minimumConfidence: 100)]
        }

        let eligibleEdges = snapshot.edges.filter { edge in
            edge.confidenceScore >= minimumConfidence
                && (allowedPredicates.isEmpty || allowedPredicates.contains(edge.predicate))
        }

        var adjacency: [String: [(nodeID: String, edge: GraphEdge)]] = [:]
        for edge in eligibleEdges {
            adjacency[edge.sourceID, default: []].append((edge.targetID, edge))
            adjacency[edge.targetID, default: []].append((edge.sourceID, edge))
        }

        var queue: [([String], [String], Int)] = [([startID], [], 100)]
        var results: [GraphPath] = []
        var bestDepthFound: Int?

        while !queue.isEmpty, results.count < maxPaths {
            let (nodes, edges, minConfidence) = queue.removeFirst()
            guard let current = nodes.last else { continue }

            if let bestDepthFound, nodes.count > bestDepthFound {
                continue
            }

            for next in adjacency[current, default: []].sorted(by: { $0.edge.confidenceScore > $1.edge.confidenceScore }) {
                guard !nodes.contains(next.nodeID) else { continue }
                let nextNodes = nodes + [next.nodeID]
                let nextEdges = edges + [next.edge.id]
                let nextMinConfidence = min(minConfidence, next.edge.confidenceScore)

                if next.nodeID == endID {
                    bestDepthFound = nextNodes.count
                    results.append(GraphPath(nodeIDs: nextNodes, edgeIDs: nextEdges, minimumConfidence: nextMinConfidence))
                    continue
                }

                if nextEdges.count < maxLength {
                    queue.append((nextNodes, nextEdges, nextMinConfidence))
                }
            }
        }

        return results
    }
}
