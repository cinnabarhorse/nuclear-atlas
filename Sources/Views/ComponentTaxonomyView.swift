import CoreModels
import GraphStore
import SwiftUI

struct ComponentTaxonomyView: View {
    @ObservedObject var model: AtlasAppModel
    @State private var query = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                TextField("Search components", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 260)
                Text("\(componentRows.count.formatted()) shown")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding([.horizontal, .top], 20)
            .padding(.bottom, 10)

            List {
                Section("Bottleneck Lens") {
                    if model.componentBottlenecks.isEmpty {
                        Text("No component bottlenecks match the current confidence threshold.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(model.componentBottlenecks.prefix(12)) { summary in
                            ComponentBottleneckRow(summary: summary, model: model)
                        }
                    }
                }

                Section("Component Taxonomy") {
                    ForEach(componentRows, id: \.id) { (component: CoreModels.Component) in
                        Button {
                            if model.filters.componentIDs.contains(component.id) {
                                model.filters.componentIDs.remove(component.id)
                            } else {
                                model.filters.componentIDs.insert(component.id)
                            }
                            model.applyFilters()
                            model.selectedSection = .graph
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(component.name)
                                        .font(.subheadline.weight(.semibold))
                                    HStack {
                                        Text(component.systemArea ?? "Uncategorized")
                                        if model.filters.componentIDs.contains(component.id) {
                                            Label("Selected", systemImage: "checkmark.circle.fill")
                                                .foregroundStyle(Color.accentColor)
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    if let description = component.description {
                                        Text(description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .listStyle(.inset)
        }
        .navigationTitle("Components")
    }

    private var componentRows: [CoreModels.Component] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return model.components }
        return model.components.filter { component in
            [
                component.name,
                component.systemArea,
                component.description
            ]
                .compactMap { $0 }
                .joined(separator: " ")
                .lowercased()
                .contains(needle)
        }
    }
}

private struct ComponentBottleneckRow: View {
    let summary: ComponentBottleneckSummary
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 8) {
                    Text(summary.component.name)
                        .font(.subheadline.weight(.semibold))
                    Badge(text: "Score \(summary.bottleneckScore)")
                    Badge(text: "Criticality \(summary.criticalityScore)")
                }

                Text(summary.component.systemArea ?? "Uncategorized")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    Label("\(summary.supplierCount) suppliers", systemImage: "building.2")
                    Label("\(summary.publicCompanyCount) public", systemImage: "building.columns")
                    Label("\(summary.evidenceCount) evidence", systemImage: "doc.text.magnifyingglass")
                    Label("Trust \(summary.bestSourceTrust)", systemImage: "checkmark.seal")
                    Label("Conf \(summary.averageConfidence)", systemImage: "gauge.with.dots.needle.67percent")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)

                if !summary.signals.isEmpty {
                    Text(summary.signals.prefix(4).joined(separator: " · "))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if !summary.topPublicCompanies.isEmpty {
                    Text(summary.topPublicCompanies.map { company in
                        [company.canonicalName, company.ticker].compactMap { $0 }.joined(separator: " ")
                    }.joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                }
            }

            Spacer(minLength: 12)

            VStack(spacing: 8) {
                Button {
                    model.focusComponentBottleneck(summary)
                } label: {
                    Image(systemName: "point.3.connected.trianglepath.dotted")
                }
                .help("Focus graph on this component")

                Button {
                    model.researchPublicExposure(summary)
                } label: {
                    Image(systemName: "building.columns")
                }
                .help("Filter public issuers by this component")
                .disabled(summary.publicCompanyCount == 0)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 6)
    }
}

private struct Badge: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.caption.bold())
            .lineLimit(1)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(.quaternary)
            .clipShape(RoundedRectangle(cornerRadius: 5))
    }
}
