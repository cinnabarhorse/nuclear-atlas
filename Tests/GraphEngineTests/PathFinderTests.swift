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

    func testForceLayoutReusesCompleteCachedPositions() {
        let nodes = [
            GraphNode(id: "a", label: "A", type: .company),
            GraphNode(id: "b", label: "B", type: .component)
        ]
        let edges = [
            GraphEdge(id: "ab", sourceID: "a", targetID: "b", predicate: .suppliesComponent, confidenceScore: 80)
        ]
        let cachedPositions = [
            "a": GraphPosition(x: 18, y: 24),
            "b": GraphPosition(x: -32, y: 11)
        ]

        let laidOut = ForceLayoutEngine(iterations: 90).layout(
            nodes: nodes,
            edges: edges,
            selectedNodeID: "a",
            cachedPositions: cachedPositions
        )

        XCTAssertEqual(laidOut.first { $0.id == "a" }?.position, GraphPosition(x: 0, y: 0))
        XCTAssertEqual(laidOut.first { $0.id == "a" }?.degree, 1)
        XCTAssertEqual(laidOut.first { $0.id == "a" }?.isSelected, true)
        XCTAssertEqual(laidOut.first { $0.id == "b" }?.position, cachedPositions["b"])
        XCTAssertEqual(laidOut.first { $0.id == "b" }?.degree, 1)
    }
}
