import CoreModels
import SwiftUI

struct ComponentTaxonomyView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        List {
            ForEach(componentRows, id: \.id) { (component: CoreModels.Component) in
                VStack(alignment: .leading, spacing: 4) {
                    Text(component.name)
                        .font(.headline)
                    HStack {
                        Text(component.systemArea ?? "Uncategorized")
                        Spacer()
                        if model.filters.componentIDs.contains(component.id) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    if let description = component.description {
                        Text(description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if model.filters.componentIDs.contains(component.id) {
                        model.filters.componentIDs.remove(component.id)
                    } else {
                        model.filters.componentIDs.insert(component.id)
                    }
                    model.applyFilters()
                    model.selectedSection = .graph
                }
            }
        }
        .navigationTitle("Component Taxonomy")
    }

    private var componentRows: [CoreModels.Component] {
        model.components
    }
}
