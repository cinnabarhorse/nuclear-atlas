import CoreModels
import GraphEngine
import GraphStore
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
                        .onChange(of: model.searchQuery) {
                            model.refreshSearchResults()
                        }
                    if model.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !model.searchResults.isEmpty {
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
                    } else if !model.catalogSearchResults.isEmpty {
                        ForEach(searchCategories, id: \.self) { category in
                            let results = model.catalogSearchResults.filter { $0.category == category }
                            if !results.isEmpty {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(category.displayName)
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                    ForEach(results.prefix(5)) { result in
                                        Button {
                                            model.openSearchResult(result)
                                        } label: {
                                            HStack(alignment: .top, spacing: 8) {
                                                Image(systemName: icon(for: category))
                                                    .frame(width: 16)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(result.title)
                                                        .lineLimit(1)
                                                    if !result.subtitle.isEmpty {
                                                        Text(result.subtitle)
                                                            .font(.caption)
                                                            .foregroundStyle(.secondary)
                                                            .lineLimit(2)
                                                    }
                                                }
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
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
                            }
                        ), in: 0...100, step: 5) { editing in
                            if !editing {
                                model.applyFilters(refreshResearch: true)
                            }
                        }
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
                    Picker("Graph scale", selection: Binding(
                        get: { model.filters.edgeLimit },
                        set: { model.applyGraphEdgeLimit($0) }
                    )) {
                        ForEach(GraphEdgeLimit.allCases) { limit in
                            Text(limit.displayName).tag(limit)
                        }
                    }
                    .help("Choose how many matched graph edges to render")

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
                        Label("Import source file", systemImage: "tray.and.arrow.down")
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
                    Button {
                        model.exportResearchBrief()
                    } label: {
                        Label("Export brief", systemImage: "doc.text")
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

    private var searchCategories: [AtlasSearchCategory] {
        [.company, .project, .component, .certification, .source, .watchlistNote, .entity]
    }

    private func icon(for category: AtlasSearchCategory) -> String {
        switch category {
        case .company:
            "building.2"
        case .project:
            "scope"
        case .component:
            "shippingbox"
        case .certification:
            "checkmark.seal"
        case .source:
            "doc.text"
        case .watchlistNote:
            "bookmark"
        case .entity:
            "circle.grid.cross"
        }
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
