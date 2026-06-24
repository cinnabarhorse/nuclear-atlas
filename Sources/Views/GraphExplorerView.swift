import CoreModels
import GraphEngine
import GraphStore
import SwiftUI

struct GraphExplorerView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
            GraphCanvasView(
                snapshot: model.graph,
                selectedNodeID: model.selectedEntity?.id,
                selectedEdgeID: model.selectedRelationship?.id,
                onSelectNode: model.selectNode,
                onSelectEdge: model.selectEdge,
                onFocusNode: model.focusNode
            )
            .equatable()
            Divider()
            pathfinder
        }
        .navigationTitle("Graph Explorer")
        .toolbar {
            Button {
                model.clearSelection()
            } label: {
                Label("Clear selection", systemImage: "xmark.circle")
            }
        }
    }

    private var toolbar: some View {
        HStack(spacing: 12) {
            Label("\(model.graph.stats.nodeCount) nodes", systemImage: "circle.grid.cross")
            Label("\(model.graph.stats.edgeCount) edges", systemImage: "point.3.connected.trianglepath.dotted")
            Label("\(model.graph.stats.hiddenCount) hidden", systemImage: "eye.slash")
            Spacer()
            Picker("Scale", selection: Binding(
                get: { model.filters.edgeLimit },
                set: { model.applyGraphEdgeLimit($0) }
            )) {
                ForEach(GraphEdgeLimit.allCases) { limit in
                    Text(limit.displayName).tag(limit)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 112)
            .help("Choose how many matched graph edges to render")
            Menu {
                ForEach(RelationshipPredicate.allCases, id: \.self) { predicate in
                    Toggle(predicate.displayName, isOn: Binding(
                        get: { model.filters.predicates.contains(predicate) },
                        set: { isOn in
                            if isOn {
                                model.filters.predicates.insert(predicate)
                            } else {
                                model.filters.predicates.remove(predicate)
                            }
                            model.applyFilters()
                        }
                    ))
                }
                Divider()
                Button("Clear relationship filter") {
                    model.filters.predicates.removeAll()
                    model.applyFilters()
                }
            } label: {
                Label("Relationships", systemImage: "line.3.horizontal.decrease.circle")
            }
        }
        .font(.callout)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var pathfinder: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    TextField("From", text: $model.pathStartQuery)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            model.updatePathStartQuerySelection()
                        }
                        .onChange(of: model.pathStartQuery) {
                            model.updatePathStartQuerySelection()
                        }
                    Picker("From", selection: $model.pathStartID) {
                        ForEach(model.visiblePathStartOptions) { entity in
                            Text(entity.canonicalName).tag(entity.id)
                        }
                    }
                    .labelsHidden()
                }
                .frame(minWidth: 160, idealWidth: 210, maxWidth: 260)

                VStack(alignment: .leading, spacing: 4) {
                    TextField("To", text: $model.pathEndQuery)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            model.updatePathEndQuerySelection()
                        }
                        .onChange(of: model.pathEndQuery) {
                            model.updatePathEndQuerySelection()
                        }
                    Picker("To", selection: $model.pathEndID) {
                        ForEach(model.visiblePathTargetOptions) { option in
                            Text("\(option.label) (\(option.kind.displayName))").tag(option.id)
                        }
                    }
                    .labelsHidden()
                }
                .frame(minWidth: 160, idealWidth: 230, maxWidth: 280)

                Button {
                    model.updatePathStartQuerySelection()
                    model.updatePathEndQuerySelection()
                    model.findPath()
                } label: {
                    Label("Find", systemImage: "point.topleft.down.curvedto.point.bottomright.up")
                }
                Button {
                    model.exportCurrentPathEvidence()
                } label: {
                    Label("Export", systemImage: "doc.text")
                }
                .disabled(model.pathResults.isEmpty)
                .help("Export current path source trail")
            }

            if !model.pathResults.isEmpty {
                ScrollView(.horizontal) {
                    HStack(alignment: .top) {
                        ForEach(model.pathResults) { path in
                            PathResultCard(path: path, model: model)
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(.bar)
    }
}

private struct PathResultCard: View {
    var path: GraphPath
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(path.nodeIDs.compactMap(label).joined(separator: " -> "))
                .font(.caption.bold())
                .lineLimit(2)
            Text("Minimum confidence \(path.minimumConfidence)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            ForEach(path.edgeIDs, id: \.self) { edgeID in
                if let edge = model.graph.edges.first(where: { $0.id == edgeID }) {
                    PathEdgeCitationRow(
                        edge: edge,
                        summary: model.pathEvidenceSummaries[edgeID],
                        onSelect: { model.selectEdge(id: edge.id) }
                    )
                }
            }
        }
        .frame(width: 360, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.quaternary)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func label(_ id: String) -> String? {
        model.graph.nodes.first(where: { $0.id == id })?.label
            ?? model.pathTargetOptions.first(where: { $0.id == id })?.label
            ?? model.allEntities.first(where: { $0.id == id })?.canonicalName
    }
}

private struct PathEdgeCitationRow: View {
    var edge: GraphEdge
    var summary: PathEvidenceSummary?
    var onSelect: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Label(edge.predicate.displayName, systemImage: "link")
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Text("\(edge.confidenceScore)")
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(edge.confidenceTierColor.opacity(0.14))
                            .foregroundStyle(edge.confidenceTierColor)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                        Label("\(summary?.evidenceDetails.count ?? edge.sourceCount)", systemImage: "doc.text")
                    }
                    if let summary {
                        Text(summary.label)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .font(.caption2)
            }
            .buttonStyle(.plain)
            .help("Open full relationship evidence")

            if let summary {
                PathCitationList(summary: summary)
            } else {
                Label("No relationship record found for this edge", systemImage: "exclamationmark.triangle")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(7)
        .overlay {
            RoundedRectangle(cornerRadius: 6)
                .stroke(.quaternary)
        }
    }
}

private struct PathCitationList: View {
    var summary: PathEvidenceSummary

    private var visibleDetails: [EvidenceDetail] {
        Array(summary.evidenceDetails.prefix(2))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            if visibleDetails.isEmpty {
                Label("No evidence rows attached", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(visibleDetails) { detail in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(detail.source.title)
                            .font(.caption2.bold())
                            .lineLimit(2)
                        Text("\(detail.source.publisher) · \(sourceTypeLabel(detail.source.sourceType)) · trust \(detail.source.trustLevel)")
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        if let quote = detail.evidence.quote, !quote.isEmpty {
                            Text(quote)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                }
                if summary.evidenceDetails.count > visibleDetails.count {
                    Text("+ \(summary.evidenceDetails.count - visibleDetails.count) more source row(s)")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .font(.caption2)
    }

    private func sourceTypeLabel(_ sourceType: SourceType) -> String {
        sourceType.rawValue.replacingOccurrences(of: "_", with: " ")
    }
}

private extension GraphEdge {
    var confidenceTierColor: Color {
        switch confidenceTier {
        case .verifiedDirect: .green
        case .strongPublicEvidence: .blue
        case .qualifiedOrCapable: .orange
        case .weakInferred: .pink
        case .unverified: .gray
        }
    }
}
