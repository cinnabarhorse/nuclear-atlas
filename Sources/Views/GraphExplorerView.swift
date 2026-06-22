import CoreModels
import GraphEngine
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
                        ForEach(model.filteredPathStartOptions) { entity in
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
                        ForEach(model.filteredPathTargetOptions) { option in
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
                    Button {
                        model.selectEdge(id: edge.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(edge.predicate.displayName)
                                Text("\(edge.confidenceScore)")
                                Label("\(edge.sourceCount)", systemImage: "doc.text")
                            }
                            if !edge.sourceTitles.isEmpty {
                                Text(edge.sourceTitles.prefix(2).joined(separator: ", "))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        .font(.caption2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(width: 260, alignment: .leading)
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
