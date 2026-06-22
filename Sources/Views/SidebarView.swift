import CoreModels
import SwiftUI

struct SidebarView: View {
    @ObservedObject var model: AtlasAppModel
    @Binding var isImportingFile: Bool

    var body: some View {
        VStack(spacing: 0) {
            List(selection: $model.selectedSection) {
                Section {
                    ForEach(AtlasSection.allCases) { section in
                        Label(section.title, systemImage: section.systemImage)
                            .tag(section)
                    }
                }

                Section("Search") {
                    TextField("Entity, ticker, component", text: $model.searchQuery)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { model.applyFilters() }
                    if !model.searchResults.isEmpty {
                        ForEach(model.searchResults.prefix(6)) { entity in
                            Button {
                                model.selectNode(id: entity.id)
                            } label: {
                                HStack {
                                    Image(systemName: icon(for: entity.entityType))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(entity.canonicalName)
                                            .lineLimit(1)
                                        if let ticker = entity.ticker {
                                            Text(ticker)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Filters") {
                    VStack(alignment: .leading) {
                        Text("Confidence \(model.filters.minimumConfidence)+")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Slider(value: Binding(
                            get: { Double(model.filters.minimumConfidence) },
                            set: {
                                model.filters.minimumConfidence = Int($0)
                                model.applyFilters()
                            }
                        ), in: 0...100, step: 5)
                    }
                    Toggle("Show inferred links", isOn: Binding(
                        get: { model.filters.includeInferred },
                        set: {
                            model.filters.includeInferred = $0
                            model.applyFilters()
                        }
                    ))
                    Picker("Public status", selection: Binding(
                        get: { model.filters.publicStatuses.first ?? .unknown },
                        set: { status in
                            model.filters.publicStatuses = status == .unknown ? [] : [status]
                            model.applyFilters()
                        }
                    )) {
                        Text("Any").tag(PublicStatus.unknown)
                        Text("Public").tag(PublicStatus.public)
                        Text("Private").tag(PublicStatus.private)
                        Text("State-owned").tag(PublicStatus.stateOwned)
                        Text("Subsidiary").tag(PublicStatus.subsidiary)
                    }

                    DisclosureGroup("Confidence tiers") {
                        ForEach(ConfidenceTier.allCases, id: \.self) { tier in
                            Toggle(tier.displayName, isOn: Binding(
                                get: { model.filters.confidenceTiers.contains(tier) },
                                set: { isOn in
                                    if isOn {
                                        model.filters.confidenceTiers.insert(tier)
                                    } else {
                                        model.filters.confidenceTiers.remove(tier)
                                    }
                                    model.applyFilters()
                                }
                            ))
                        }
                    }
                }

                Section("Components") {
                    ForEach(model.components.prefix(8)) { component in
                        Toggle(component.name, isOn: Binding(
                            get: { model.filters.componentIDs.contains(component.id) },
                            set: { isOn in
                                if isOn {
                                    model.filters.componentIDs.insert(component.id)
                                } else {
                                    model.filters.componentIDs.remove(component.id)
                                }
                                model.applyFilters()
                            }
                        ))
                    }
                }

                Section("Countries") {
                    if countryCodes.isEmpty {
                        Text("No country metadata")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(countryCodes, id: \.self) { code in
                            Toggle(code, isOn: Binding(
                                get: { model.filters.countryCodes.contains(code) },
                                set: { isOn in
                                    if isOn {
                                        model.filters.countryCodes.insert(code)
                                    } else {
                                        model.filters.countryCodes.remove(code)
                                    }
                                    model.applyFilters()
                                }
                            ))
                        }
                    }
                }

                Section("Data") {
                    Button {
                        isImportingFile = true
                    } label: {
                        Label("Import CSV or JSON", systemImage: "tray.and.arrow.down")
                    }
                    Button {
                        model.loadSampleImport()
                    } label: {
                        Label("Load sample import", systemImage: "doc.badge.plus")
                    }
                    Button {
                        model.exportCurrentGraph()
                    } label: {
                        Label("Export graph", systemImage: "square.and.arrow.up")
                    }
                }
            }

            HStack {
                Text(model.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Text("\(model.graph.stats.hiddenCount) hidden")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .background(.bar)
        }
    }

    private var countryCodes: [String] {
        Array(Set(model.allEntities.compactMap(\.countryCode))).sorted()
    }

    private func icon(for type: EntityType) -> String {
        switch type {
        case .company, .subsidiary:
            "building.2"
        case .facility:
            "wrench.and.screwdriver"
        case .reactorProject:
            "scope"
        case .reactorDesign:
            "atom"
        case .component:
            "shippingbox"
        case .certification:
            "checkmark.seal"
        case .sourceDocument:
            "doc.text"
        case .country:
            "globe"
        case .security:
            "chart.line.uptrend.xyaxis"
        case .unknown:
            "questionmark.circle"
        }
    }
}
