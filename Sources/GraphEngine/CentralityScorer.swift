import Foundation

public enum CentralityScorer {
    public static func degreeScores(snapshot: GraphSnapshot) -> [String: Int] {
        snapshot.edges.reduce(into: [String: Int]()) { scores, edge in
            scores[edge.sourceID, default: 0] += 1
            scores[edge.targetID, default: 0] += 1
        }
    }
}
