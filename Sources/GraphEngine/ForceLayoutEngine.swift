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
        var positions: [String: GraphPosition] = [:]
        for (index, id) in sortedIDs.enumerated() {
            if let cached = cachedPositions[id] {
                positions[id] = cached
                continue
            }
            let angle = (Double(index) / Double(max(sortedIDs.count, 1))) * .pi * 2
            let hashNudge = Double(Slug.stableHash(id) % 10_000) / 10_000.0
            let radius = canvasRadius * (0.35 + hashNudge * 0.45)
            positions[id] = GraphPosition(x: cos(angle) * radius, y: sin(angle) * radius)
        }

        let iterationCount: Int
        if nodes.count > 900 {
            iterationCount = min(iterations, 18)
        } else if nodes.count > 450 {
            iterationCount = min(iterations, 35)
        } else {
            iterationCount = iterations
        }

        for _ in 0..<iterationCount {
            var deltas = Dictionary(uniqueKeysWithValues: sortedIDs.map { ($0, GraphPosition(x: 0, y: 0)) })

            for i in 0..<sortedIDs.count {
                for j in (i + 1)..<sortedIDs.count {
                    let aID = sortedIDs[i]
                    let bID = sortedIDs[j]
                    guard let a = positions[aID], let b = positions[bID] else { continue }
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
                    deltas[aID]?.x += nx * force
                    deltas[aID]?.y += ny * force
                    deltas[bID]?.x -= nx * force
                    deltas[bID]?.y -= ny * force

                    if distance < collisionPadding {
                        let push = (collisionPadding - distance) * 0.5
                        deltas[aID]?.x += nx * push
                        deltas[aID]?.y += ny * push
                        deltas[bID]?.x -= nx * push
                        deltas[bID]?.y -= ny * push
                    }
                }
            }

            for edge in edges {
                guard let a = positions[edge.sourceID], let b = positions[edge.targetID] else { continue }
                let dx = b.x - a.x
                let dy = b.y - a.y
                let distance = max(0.01, sqrt(dx * dx + dy * dy))
                let displacement = (distance - springLength) * springStrength
                let nx = dx / distance
                let ny = dy / distance
                deltas[edge.sourceID]?.x += nx * displacement
                deltas[edge.sourceID]?.y += ny * displacement
                deltas[edge.targetID]?.x -= nx * displacement
                deltas[edge.targetID]?.y -= ny * displacement
            }

            for id in sortedIDs where id != selectedNodeID {
                guard let delta = deltas[id], var position = positions[id] else { continue }
                position.x += max(-18, min(18, delta.x))
                position.y += max(-18, min(18, delta.y))
                position.x = max(-canvasRadius, min(canvasRadius, position.x))
                position.y = max(-canvasRadius, min(canvasRadius, position.y))
                positions[id] = position
            }

            if let selectedNodeID {
                positions[selectedNodeID] = GraphPosition(x: 0, y: 0)
            }
        }

        let degrees = edges.reduce(into: [String: Int]()) { partialResult, edge in
            partialResult[edge.sourceID, default: 0] += 1
            partialResult[edge.targetID, default: 0] += 1
        }

        return nodes.map { node in
            var copy = node
            copy.position = positions[node.id] ?? .init(x: 0, y: 0)
            copy.degree = degrees[node.id, default: 0]
            copy.isSelected = node.id == selectedNodeID
            return copy
        }
    }
}
