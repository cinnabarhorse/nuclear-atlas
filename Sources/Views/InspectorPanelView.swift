import SwiftUI

struct InspectorPanelView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        Group {
            if let entity = model.selectedEntity {
                NodeInspectorView(model: model, entity: entity)
            } else if let relationship = model.selectedRelationship {
                EdgeInspectorView(model: model, relationship: relationship)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    Label("No selection", systemImage: "sidebar.right")
                        .font(.headline)
                    Text("Select a node or edge in the graph.")
                        .foregroundStyle(.secondary)
                    Divider()
                    EvidenceListView(details: [])
                }
                .padding()
            }
        }
        .navigationTitle("Inspector")
    }
}
