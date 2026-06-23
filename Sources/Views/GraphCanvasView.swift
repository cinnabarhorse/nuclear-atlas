import CoreGraphics
import GraphEngine
import SwiftUI

struct GraphCanvasView: View, Equatable {
    var snapshot: GraphSnapshot
    var selectedNodeID: String?
    var selectedEdgeID: String?
    var onSelectNode: (String) -> Void
    var onSelectEdge: (String) -> Void
    var onFocusNode: (String) -> Void

    @State private var zoom: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var dragOrigin: CGSize = .zero
    @State private var pinnedPositions: [String: GraphPosition] = [:]
    @State private var draggedNodeID: String?
    @State private var nodeDragOrigin: GraphPosition?
    @State private var lastTappedNodeID: String?
    @State private var lastTapDate = Date.distantPast

    nonisolated static func == (lhs: GraphCanvasView, rhs: GraphCanvasView) -> Bool {
        lhs.snapshot.id == rhs.snapshot.id
            && lhs.snapshot.generatedAt == rhs.snapshot.generatedAt
            && lhs.selectedNodeID == rhs.selectedNodeID
            && lhs.selectedEdgeID == rhs.selectedEdgeID
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topTrailing) {
                Canvas { context, size in
                    draw(context: context, size: size)
                }
                .background(Color(nsColor: .textBackgroundColor))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard abs(value.translation.width) > 3 || abs(value.translation.height) > 3 else { return }
                            if draggedNodeID == nil, nodeDragOrigin == nil, let node = hitNode(location: value.startLocation, size: geometry.size) {
                                draggedNodeID = node.id
                                nodeDragOrigin = nodePosition(node)
                                onSelectNode(node.id)
                            }

                            if let draggedNodeID, let nodeDragOrigin {
                                pinnedPositions[draggedNodeID] = GraphPosition(
                                    x: nodeDragOrigin.x + Double(value.translation.width / max(zoom, 0.01)),
                                    y: nodeDragOrigin.y + Double(value.translation.height / max(zoom, 0.01))
                                )
                            } else {
                                offset = CGSize(width: dragOrigin.width + value.translation.width, height: dragOrigin.height + value.translation.height)
                            }
                        }
                        .onEnded { value in
                            if abs(value.translation.width) < 4, abs(value.translation.height) < 4 {
                                hitTest(location: value.location, size: geometry.size)
                            } else if draggedNodeID != nil {
                                draggedNodeID = nil
                                nodeDragOrigin = nil
                            } else {
                                dragOrigin = offset
                            }
                        }
                )

                HStack(spacing: 8) {
                    Button {
                        zoom = max(0.35, zoom - 0.15)
                    } label: {
                        Label("Zoom out", systemImage: "minus.magnifyingglass")
                    }
                    Button {
                        zoom = min(2.6, zoom + 0.15)
                    } label: {
                        Label("Zoom in", systemImage: "plus.magnifyingglass")
                    }
                    Button {
                        zoom = 1
                        offset = .zero
                        dragOrigin = .zero
                        pinnedPositions = [:]
                        draggedNodeID = nil
                        nodeDragOrigin = nil
                    } label: {
                        Label("Reset view", systemImage: "arrow.counterclockwise")
                    }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .padding(12)
            }
        }
    }

    private func draw(context: GraphicsContext, size: CGSize) {
        let pointsByID = screenPointsByNodeID(size: size)
        let highlightedNodeCount = snapshot.nodes.reduce(0) { count, node in
            count + (node.isHighlighted ? 1 : 0)
        }

        for edge in snapshot.edges {
            guard let a = pointsByID[edge.sourceID], let b = pointsByID[edge.targetID] else { continue }
            var path = Path()
            path.move(to: a)
            path.addLine(to: b)
            let selected = edge.id == selectedEdgeID
            let style = StrokeStyle(lineWidth: selected ? 3 : max(1, CGFloat(edge.confidenceScore) / 45), lineCap: .round, dash: edge.isInferred ? [6, 5] : [])
            context.stroke(path, with: .color(edgeColor(edge)), style: style)

            let showEdgeAnnotation = selected || (zoom > 1.35 && snapshot.edges.count <= 180)
            if showEdgeAnnotation {
                let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
                context.draw(
                    Text(edge.predicate.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary),
                    at: CGPoint(x: mid.x, y: mid.y - 8)
                )
                if edge.sourceCount > 0 || edge.hasUnsupportedDemoWarning {
                    let badge = edge.hasUnsupportedDemoWarning ? "!" : "\(edge.sourceCount)"
                    context.draw(Text(badge).font(.caption2).bold().foregroundStyle(.white), at: CGPoint(x: mid.x, y: mid.y + 10))
                }
            }
        }

        for node in snapshot.nodes {
            guard let point = pointsByID[node.id] else { continue }
            let radius = CGFloat(12 + min(10, node.degree * 2)) * max(0.85, zoom * 0.5)
            let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
            if node.isHighlighted {
                context.stroke(Path(ellipseIn: rect.insetBy(dx: -6, dy: -6)), with: .color(.yellow.opacity(0.85)), lineWidth: 3)
            }
            context.fill(Path(ellipseIn: rect), with: .color(nodeColor(node)))
            context.stroke(Path(ellipseIn: rect), with: .color(node.id == selectedNodeID ? .accentColor : .white.opacity(0.75)), lineWidth: node.id == selectedNodeID ? 4 : 1.5)
            if pinnedPositions[node.id] != nil {
                context.stroke(Path(ellipseIn: rect.insetBy(dx: -4, dy: -4)), with: .color(.secondary.opacity(0.65)), lineWidth: 1.5)
            }
            if shouldDrawLabel(for: node, highlightedNodeCount: highlightedNodeCount) {
                context.draw(Text(node.label).font(.caption).foregroundStyle(.primary), at: CGPoint(x: point.x, y: point.y + radius + 12))
            }
        }
    }

    private func shouldDrawLabel(for node: GraphNode, highlightedNodeCount: Int) -> Bool {
        if node.id == selectedNodeID || pinnedPositions[node.id] != nil {
            return true
        }
        if node.isHighlighted && highlightedNodeCount <= 40 {
            return true
        }
        if snapshot.nodes.count <= 140 {
            return zoom > 0.65
        }
        if snapshot.nodes.count <= 320 {
            return zoom > 1.25 && node.degree >= 2
        }
        return zoom > 1.6 && node.degree >= 5
    }

    private func hitTest(location: CGPoint, size: CGSize) {
        let pointsByID = screenPointsByNodeID(size: size)
        if let node = hitNode(location: location, pointsByID: pointsByID) {
            let now = Date()
            if node.id == lastTappedNodeID, now.timeIntervalSince(lastTapDate) < 0.35 {
                onFocusNode(node.id)
                lastTappedNodeID = nil
                lastTapDate = .distantPast
            } else {
                onSelectNode(node.id)
                lastTappedNodeID = node.id
                lastTapDate = now
            }
            return
        }

        var candidate: GraphEdge?
        var candidateDistance = CGFloat.greatestFiniteMagnitude
        for edge in snapshot.edges {
            guard let a = pointsByID[edge.sourceID], let b = pointsByID[edge.targetID] else { continue }
            let distance = squaredDistanceToSegment(location, a, b)
            if distance < candidateDistance {
                candidate = edge
                candidateDistance = distance
            }
        }
        if let candidate,
           let sourcePoint = pointsByID[candidate.sourceID],
           let targetPoint = pointsByID[candidate.targetID],
           squaredDistanceToSegment(location, sourcePoint, targetPoint) < 144 {
            onSelectEdge(candidate.id)
        }
    }

    private func hitNode(location: CGPoint, size: CGSize) -> GraphNode? {
        hitNode(location: location, pointsByID: screenPointsByNodeID(size: size))
    }

    private func hitNode(location: CGPoint, pointsByID: [String: CGPoint]) -> GraphNode? {
        var closestNode: GraphNode?
        var closestDistance = CGFloat.greatestFiniteMagnitude
        for node in snapshot.nodes {
            guard let point = pointsByID[node.id] else { continue }
            let distance = squaredDistance(location, point)
            if distance < closestDistance {
                closestNode = node
                closestDistance = distance
            }
        }
        return closestDistance < 784 ? closestNode : nil
    }

    private func nodePosition(_ node: GraphNode) -> GraphPosition {
        pinnedPositions[node.id] ?? node.position
    }

    private func screenPointsByNodeID(size: CGSize) -> [String: CGPoint] {
        Dictionary(uniqueKeysWithValues: snapshot.nodes.map { node in
            (node.id, screenPoint(for: nodePosition(node), size: size))
        })
    }

    private func screenPoint(for position: GraphPosition, size: CGSize) -> CGPoint {
        CGPoint(
            x: size.width / 2 + offset.width + CGFloat(position.x) * zoom,
            y: size.height / 2 + offset.height + CGFloat(position.y) * zoom
        )
    }

    private func squaredDistance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = a.x - b.x
        let dy = a.y - b.y
        return dx * dx + dy * dy
    }

    private func squaredDistanceToSegment(_ point: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x
        let dy = b.y - a.y
        guard dx != 0 || dy != 0 else { return squaredDistance(point, a) }
        let t = max(0, min(1, ((point.x - a.x) * dx + (point.y - a.y) * dy) / (dx * dx + dy * dy)))
        let projection = CGPoint(x: a.x + t * dx, y: a.y + t * dy)
        return squaredDistance(point, projection)
    }

    private func nodeColor(_ node: GraphNode) -> Color {
        switch node.type {
        case .company, .subsidiary:
            node.publicStatus == .public ? .green : .blue
        case .component:
            .orange
        case .certification:
            .purple
        case .reactorProject, .reactorDesign:
            .red
        case .facility:
            .teal
        default:
            .gray
        }
    }

    private func edgeColor(_ edge: GraphEdge) -> Color {
        if edge.hasUnsupportedDemoWarning { return .gray }
        switch edge.confidenceTier {
        case .verifiedDirect:
            return .green
        case .strongPublicEvidence:
            return .blue
        case .qualifiedOrCapable:
            return .orange
        case .weakInferred:
            return .pink
        case .unverified:
            return .gray
        }
    }
}
