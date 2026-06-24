import GraphStore
import SwiftUI

struct HomeDashboardView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                    StatTile(title: "Catalog Companies", value: model.coverageStats.companyCount.formatted(), systemImage: "building.2")
                    StatTile(title: "Ticker Links", value: model.coverageStats.marketLinkedCompanyCount.formatted(), systemImage: "chart.line.uptrend.xyaxis")
                    StatTile(title: "Evidence", value: model.coverageStats.evidenceCount.formatted(), systemImage: "doc.text.magnifyingglass")
                    StatTile(title: "Canvas Nodes", value: model.graph.stats.nodeCount.formatted(), systemImage: "circle.grid.cross")
                }

                HStack {
                    Label("\(model.graph.stats.edgeCount.formatted()) visible edges", systemImage: "point.3.connected.trianglepath.dotted")
                    Label("\(model.graph.stats.hiddenCount.formatted()) hidden by filters/canvas cap", systemImage: "eye.slash")
                    Label("\(model.coverageStats.companyCount.formatted()) companies in catalog", systemImage: "list.bullet.rectangle")
                    Spacer()
                    Button {
                        model.exportResearchBrief()
                    } label: {
                        Label("Brief", systemImage: "doc.text")
                    }
                    .help("Export research brief")
                    Button {
                        model.selectedSection = .companies
                    } label: {
                        Label("Companies", systemImage: "building.2")
                    }
                    .help("Open companies")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                ResearchRadarSection(model: model)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Watchlist")
                        .font(.headline)
                    ForEach(model.watchlist.prefix(5)) { detail in
                        Button {
                            model.selectNode(id: detail.entity.id)
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(detail.entity.canonicalName)
                                    Text(detail.item.userTags.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                        Divider()
                    }
                }

                WatchlistActionQueueSection(model: model)

                RegionalExposureSection(model: model)

                PublicEquityResearchSection(model: model)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Current Graph")
                        .font(.headline)
                    Text("Minimum confidence \(model.filters.minimumConfidence), inferred links \(model.filters.includeInferred ? "shown" : "hidden"), graph scale \(model.filters.edgeLimit.displayName).")
                        .foregroundStyle(.secondary)
                    Button {
                        model.selectedSection = .graph
                    } label: {
                        Label("Open graph", systemImage: "point.3.connected.trianglepath.dotted")
                    }
                }
            }
            .padding(24)
        }
        .navigationTitle("Nuclear Supply Atlas")
    }
}

private struct ResearchRadarSection: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Research Radar")
                    .font(.headline)
                Spacer()
                Text("\(model.researchRadar.count) signals")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if model.researchRadar.isEmpty {
                Text("No radar signals match the current atlas state.")
                    .foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 10)], spacing: 10) {
                    ForEach(model.researchRadar) { item in
                        Button {
                            model.openRadarItem(item)
                        } label: {
                            RadarCard(item: item)
                        }
                        .buttonStyle(.plain)
                        .help(item.subtitle)
                    }
                }
            }
        }
    }
}

private struct RadarCard: View {
    var item: ResearchRadarItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: item.systemImage)
                    .foregroundStyle(.blue)
                    .frame(width: 18)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Text(item.subtitle)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)
                }
                Spacer(minLength: 8)
                Text(item.metric)
                    .font(.caption.bold())
                    .lineLimit(1)
            }
            Text(item.detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 94, alignment: .topLeading)
        .padding(10)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct WatchlistActionQueueSection: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Watchlist Action Queue")
                    .font(.headline)
                Spacer()
                Text("\(model.watchlistActions.count) actions")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if model.watchlistActions.isEmpty {
                Text("No watchlist actions yet.")
                    .foregroundStyle(.secondary)
            } else {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(model.watchlistActions.prefix(6)) { action in
                        Button {
                            model.openWatchlistAction(action)
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: action.systemImage)
                                    .foregroundStyle(.blue)
                                    .frame(width: 18)
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(action.entityName)
                                            .font(.subheadline.bold())
                                        Text("P\(action.priority)")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(.quaternary)
                                            .clipShape(RoundedRectangle(cornerRadius: 4))
                                    }
                                    Text(action.title)
                                        .font(.caption.bold())
                                    Text(action.detail)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(.plain)
                        Divider()
                    }
                }
            }
        }
    }
}

private struct RegionalExposureSection: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Regional Exposure")
                    .font(.headline)
                Spacer()
                Text("\(model.countryExposures.count.formatted()) regions")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if model.countryExposures.isEmpty {
                Text("No country-backed supplier relationships match the current confidence threshold.")
                    .foregroundStyle(.secondary)
            } else {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(model.countryExposures.prefix(8)) { summary in
                        CountryExposureRow(summary: summary, model: model)
                        Divider()
                    }
                }
            }
        }
    }
}

private struct CountryExposureRow: View {
    let summary: CountryExposureSummary
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        Button {
            model.focusCountryExposure(summary)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Text(summary.countryCode)
                            .font(.subheadline.bold())
                        Text("Score \(summary.exposureScore)")
                            .font(.caption.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(.quaternary)
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                    }

                    HStack(spacing: 10) {
                        Label("\(summary.supplierCount) suppliers", systemImage: "building.2")
                        Label("\(summary.publicExposureCount) public", systemImage: "building.columns")
                        Label("\(summary.componentCount) components", systemImage: "shippingbox")
                        Label("\(summary.scarceCriticalComponentCount) scarce critical", systemImage: "exclamationmark.triangle")
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                    if !summary.topComponents.isEmpty {
                        Text(summary.topComponents.prefix(3).map { $0.component.name }.joined(separator: ", "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    if !summary.signals.isEmpty {
                        Text(summary.signals.prefix(4).joined(separator: "; "))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
        .help("Focus graph on \(summary.countryCode) supplier relationships")
    }
}

private struct PublicEquityResearchSection: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Public Issuers to Research")
                    .font(.headline)
                Spacer()
                Text("\(model.publicEquityCandidates.count.formatted()) candidates from \(model.coverageStats.marketLinkedCompanyCount.formatted()) ticker-linked companies")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Button {
                    model.selectedSection = .publicIssuers
                } label: {
                    Label("All issuers", systemImage: "chart.line.uptrend.xyaxis")
                }
                .controlSize(.small)
                .help("Open public issuers")
            }

            HStack(spacing: 8) {
                TextField("Min $M", text: $model.publicEquityMinimumMarketCapMillions)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 92)
                    .onSubmit(model.applyPublicEquityFilters)
                TextField("Max $M", text: $model.publicEquityMaximumMarketCapMillions)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 92)
                    .onSubmit(model.applyPublicEquityFilters)
                TextField("Component", text: $model.publicEquityComponentQuery)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 150)
                    .onSubmit(model.applyPublicEquityFilters)
                Toggle("Reg/cert/filing", isOn: $model.publicEquityRequiresQualifiedSource)
                    .toggleStyle(.checkbox)
                    .onChange(of: model.publicEquityRequiresQualifiedSource) {
                        model.applyPublicEquityFilters()
                    }
                Button {
                    model.applyPublicEquityFilters()
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
                .help("Apply public issuer filters")
            }

            HStack(spacing: 6) {
                ForEach(componentShortcuts, id: \.query) { shortcut in
                    Button {
                        model.applyPublicEquityComponentFilter(shortcut.query)
                    } label: {
                        Text(shortcut.label)
                    }
                    .controlSize(.small)
                }
                if !model.publicEquityComponentQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button {
                        model.applyPublicEquityComponentFilter("")
                    } label: {
                        Label("Clear", systemImage: "xmark.circle")
                    }
                    .controlSize(.small)
                }
            }

            if model.publicEquityCandidates.isEmpty {
                Text("No public companies match the current filters.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(model.publicEquityCandidates.prefix(8)) { candidate in
                    Button {
                        model.selectNode(id: candidate.entity.id)
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 8) {
                                    Text(candidate.entity.canonicalName)
                                        .font(.subheadline.bold())
                                    if let ticker = candidate.entity.ticker {
                                        Text([ticker, candidate.entity.exchange].compactMap(\.self).joined(separator: " · "))
                                            .font(.caption.bold())
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .background(.quaternary)
                                            .clipShape(RoundedRectangle(cornerRadius: 5))
                                    }
                                    Text(AtlasFormatters.marketCap(candidate.entity.manualMarketCapUSD))
                                        .font(.caption.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(.quaternary)
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                    Text("Score \(candidate.researchScore)")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(.quaternary)
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                }
                                if !candidate.componentNames.isEmpty {
                                    Text(candidate.componentNames.prefix(4).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                if !candidate.rankingSignals.isEmpty {
                                    Text(candidate.rankingSignals.prefix(3).joined(separator: "; "))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                HStack(spacing: 12) {
                                    Label("\(candidate.relationshipCount) links", systemImage: "point.3.connected.trianglepath.dotted")
                                    Label("\(candidate.evidenceCount) evidence", systemImage: "doc.text.magnifyingglass")
                                    Label("Trust \(candidate.bestSourceTrust)", systemImage: "checkmark.seal")
                                    if candidate.qualifiedSourceCount > 0 {
                                        Label("\(candidate.qualifiedSourceCount) qualified", systemImage: "building.columns")
                                    }
                                }
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
        }
    }

    private var componentShortcuts: [(label: String, query: String)] {
        [
            ("Forgings", "forgings"),
            ("Valves", "valves"),
            ("Pumps", "pumps"),
            ("Fuel", "fuel"),
            ("Testing", "testing"),
            ("I&C", "I&C")
        ]
    }
}

private struct StatTile: View {
    var title: String
    var value: String
    var systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.blue)
            Text(value)
                .font(.system(size: 30, weight: .semibold, design: .rounded))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
