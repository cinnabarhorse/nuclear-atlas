import CoreGraphics
import GraphEngine
import SwiftUI

struct GraphCanvasView: View {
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
        let nodesByID = Dictionary(uniqueKeysWithValues: snapshot.nodes.map { ($0.id, $0) })

        for edge in snapshot.edges {
            guard let source = nodesByID[edge.sourceID], let target = nodesByID[edge.targetID] else { continue }
            let a = screenPoint(for: nodePosition(source), size: size)
            let b = screenPoint(for: nodePosition(target), size: size)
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

        let highlightedNodeCount = snapshot.nodes.filter(\.isHighlighted).count
        for node in snapshot.nodes {
            let point = screenPoint(for: nodePosition(node), size: size)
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
        let nodesByID = Dictionary(uniqueKeysWithValues: snapshot.nodes.map { ($0.id, $0) })
        if let node = hitNode(location: location, size: size) {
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

        let candidate = snapshot.edges.min { lhs, rhs in
            guard let lhsA = nodesByID[lhs.sourceID], let lhsB = nodesByID[lhs.targetID],
                  let rhsA = nodesByID[rhs.sourceID], let rhsB = nodesByID[rhs.targetID] else {
                return false
            }
            return distanceToSegment(location, screenPoint(for: nodePosition(lhsA), size: size), screenPoint(for: nodePosition(lhsB), size: size))
                < distanceToSegment(location, screenPoint(for: nodePosition(rhsA), size: size), screenPoint(for: nodePosition(rhsB), size: size))
        }
        if let candidate,
           let a = nodesByID[candidate.sourceID],
           let b = nodesByID[candidate.targetID],
           distanceToSegment(location, screenPoint(for: nodePosition(a), size: size), screenPoint(for: nodePosition(b), size: size)) < 12 {
            onSelectEdge(candidate.id)
        }
    }

    private func hitNode(location: CGPoint, size: CGSize) -> GraphNode? {
        guard let node = snapshot.nodes.min(by: { a, b in
            distance(location, screenPoint(for: nodePosition(a), size: size)) < distance(location, screenPoint(for: nodePosition(b), size: size))
        }) else {
            return nil
        }
        return distance(location, screenPoint(for: nodePosition(node), size: size)) < 28 ? node : nil
    }

    private func nodePosition(_ node: GraphNode) -> GraphPosition {
        pinnedPositions[node.id] ?? node.position
    }

    private func screenPoint(for position: GraphPosition, size: CGSize) -> CGPoint {
        CGPoint(
            x: size.width / 2 + offset.width + CGFloat(position.x) * zoom,
            y: size.height / 2 + offset.height + CGFloat(position.y) * zoom
        )
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }

    private func distanceToSegment(_ point: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x
        let dy = b.y - a.y
        guard dx != 0 || dy != 0 else { return distance(point, a) }
        let t = max(0, min(1, ((point.x - a.x) * dx + (point.y - a.y) * dy) / (dx * dx + dy * dy)))
        let projection = CGPoint(x: a.x + t * dx, y: a.y + t * dy)
        return distance(point, projection)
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
