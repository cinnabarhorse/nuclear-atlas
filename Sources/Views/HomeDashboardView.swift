import GraphStore
import SwiftUI

struct HomeDashboardView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    StatTile(title: "Nodes", value: "\(model.graph.stats.nodeCount)", systemImage: "circle.grid.cross")
                    StatTile(title: "Edges", value: "\(model.graph.stats.edgeCount)", systemImage: "point.3.connected.trianglepath.dotted")
                    StatTile(title: "Watchlist", value: "\(model.watchlist.count)", systemImage: "bookmark")
                }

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

                PublicEquityResearchSection(model: model)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Current Graph")
                        .font(.headline)
                    Text("Minimum confidence \(model.filters.minimumConfidence), inferred links \(model.filters.includeInferred ? "shown" : "hidden").")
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

private struct PublicEquityResearchSection: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Public Equities to Research")
                .font(.headline)

            if model.publicEquityCandidates.isEmpty {
                Text("No public companies match the current confidence filter.")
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
                                }
                                if !candidate.componentNames.isEmpty {
                                    Text(candidate.componentNames.prefix(4).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                HStack(spacing: 12) {
                                    Label("\(candidate.relationshipCount) links", systemImage: "point.3.connected.trianglepath.dotted")
                                    Label("\(candidate.evidenceCount) evidence", systemImage: "doc.text.magnifyingglass")
                                    Label("Trust \(candidate.bestSourceTrust)", systemImage: "checkmark.seal")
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
