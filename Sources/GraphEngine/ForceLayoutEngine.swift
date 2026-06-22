import CoreModels
import Foundation
import Utilities

public struct ForceLayoutEngine: Sendable {
    public var iterations: Int
    public var canvasRadius: Double
    public var repulsion: Double
    public var springLength: Double
    public var springStrength: Double
    public var collisionPadding: Double

    public init(
        iterations: Int = 90,
        canvasRadius: Double = 320,
        repulsion: Double = 7_500,
        springLength: Double = 135,
        springStrength: Double = 0.035,
        collisionPadding: Double = 28
    ) {
        self.iterations = iterations
        self.canvasRadius = canvasRadius
        self.repulsion = repulsion
        self.springLength = springLength
        self.springStrength = springStrength
        self.collisionPadding = collisionPadding
    }

    public func layout(nodes: [GraphNode], edges: [GraphEdge], selectedNodeID: String?, cachedPositions: [String: GraphPosition] = [:]) -> [GraphNode] {
        guard !nodes.isEmpty else { return [] }

        let sortedIDs = nodes.map(\.id).sorted()
        let indexByID = Dictionary(uniqueKeysWithValues: sortedIDs.enumerated().map { ($0.element, $0.offset) })
        var positions = Array(repeating: GraphPosition(x: 0, y: 0), count: sortedIDs.count)
        for (index, id) in sortedIDs.enumerated() {
            if let cached = cachedPositions[id] {
                positions[index] = cached
                continue
            }
            let angle = (Double(index) / Double(max(sortedIDs.count, 1))) * .pi * 2
            let hashNudge = Double(Slug.stableHash(id) % 10_000) / 10_000.0
            let radius = canvasRadius * (0.35 + hashNudge * 0.45)
            positions[index] = GraphPosition(x: cos(angle) * radius, y: sin(angle) * radius)
        }
        let indexedEdges = edges.compactMap { edge -> (source: Int, target: Int)? in
            guard let source = indexByID[edge.sourceID], let target = indexByID[edge.targetID] else { return nil }
            return (source, target)
        }
        let selectedIndex = selectedNodeID.flatMap { indexByID[$0] }

        let iterationCount: Int
        if nodes.count > 900 {
            iterationCount = min(iterations, 18)
        } else if nodes.count > 450 {
            iterationCount = min(iterations, 35)
        } else if nodes.count > 300 {
            iterationCount = min(iterations, 32)
        } else {
            iterationCount = iterations
        }

        for _ in 0..<iterationCount {
            var deltas = Array(repeating: GraphPosition(x: 0, y: 0), count: sortedIDs.count)

            for i in 0..<sortedIDs.count {
                for j in (i + 1)..<sortedIDs.count {
                    let a = positions[i]
                    let b = positions[j]
                    var dx = a.x - b.x
                    let dy = a.y - b.y
                    var distance = sqrt(dx * dx + dy * dy)
                    if distance < 0.01 {
                        distance = 0.01
                        dx = 0.01
                    }
                    let force = repulsion / (distance * distance)
                    let nx = dx / distance
                    let ny = dy / distance
                    deltas[i].x += nx * force
                    deltas[i].y += ny * force
                    deltas[j].x -= nx * force
                    deltas[j].y -= ny * force

                    if distance < collisionPadding {
                        let push = (collisionPadding - distance) * 0.5
                        deltas[i].x += nx * push
                        deltas[i].y += ny * push
                        deltas[j].x -= nx * push
                        deltas[j].y -= ny * push
                    }
                }
            }

            for edge in indexedEdges {
                let a = positions[edge.source]
                let b = positions[edge.target]
                let dx = b.x - a.x
                let dy = b.y - a.y
                let distance = max(0.01, sqrt(dx * dx + dy * dy))
                let displacement = (distance - springLength) * springStrength
                let nx = dx / distance
                let ny = dy / distance
                deltas[edge.source].x += nx * displacement
                deltas[edge.source].y += ny * displacement
                deltas[edge.target].x -= nx * displacement
                deltas[edge.target].y -= ny * displacement
            }

            for index in positions.indices where index != selectedIndex {
                let delta = deltas[index]
                var position = positions[index]
                position.x += max(-18, min(18, delta.x))
                position.y += max(-18, min(18, delta.y))
                position.x = max(-canvasRadius, min(canvasRadius, position.x))
                position.y = max(-canvasRadius, min(canvasRadius, position.y))
                positions[index] = position
            }

            if let selectedIndex {
                positions[selectedIndex] = GraphPosition(x: 0, y: 0)
            }
        }

        var degrees = Array(repeating: 0, count: sortedIDs.count)
        for edge in indexedEdges {
            degrees[edge.source] += 1
            degrees[edge.target] += 1
        }

        return nodes.map { node in
            var copy = node
            if let index = indexByID[node.id] {
                copy.position = positions[index]
                copy.degree = degrees[index]
            }
            copy.isSelected = node.id == selectedNodeID
            return copy
        }
    }
}
