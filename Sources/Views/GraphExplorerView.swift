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
            HStack {
                Picker("From", selection: $model.pathStartID) {
                    ForEach(model.allEntities) { entity in
                        Text(entity.canonicalName).tag(entity.id)
                    }
                }
                Picker("To", selection: $model.pathEndID) {
                    ForEach(model.allEntities) { entity in
                        Text(entity.canonicalName).tag(entity.id)
                    }
                }
                Button {
                    model.findPath()
                } label: {
                    Label("Find", systemImage: "point.topleft.down.curvedto.point.bottomright.up")
                }
            }

            if !model.pathResults.isEmpty {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(model.pathResults) { path in
                            Text(path.nodeIDs.compactMap { id in model.graph.nodes.first(where: { $0.id == id })?.label }.joined(separator: " -> "))
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(.quaternary)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(.bar)
    }
}
