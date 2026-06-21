import CoreModels
import GraphEngine
import XCTest

final class PathFinderTests: XCTestCase {
    func testBreadthFirstPathfindingUsesConfidenceFilter() {
        let snapshot = GraphSnapshot(
            nodes: [
                GraphNode(id: "a", label: "A", type: .company),
                GraphNode(id: "b", label: "B", type: .company),
                GraphNode(id: "c", label: "C", type: .company)
            ],
            edges: [
                GraphEdge(id: "ab", sourceID: "a", targetID: "b", predicate: .suppliesTo, confidenceScore: 80),
                GraphEdge(id: "bc", sourceID: "b", targetID: "c", predicate: .contractedBy, confidenceScore: 70),
                GraphEdge(id: "ac-low", sourceID: "a", targetID: "c", predicate: .likelyRelatedTo, confidenceScore: 20)
            ]
        )

        let paths = PathFinder().findPaths(in: snapshot, startID: "a", endID: "c", minimumConfidence: 50)
        XCTAssertEqual(paths.first?.nodeIDs, ["a", "b", "c"])
        XCTAssertEqual(paths.first?.edgeIDs, ["ab", "bc"])
        XCTAssertEqual(paths.first?.minimumConfidence, 70)
    }
}
