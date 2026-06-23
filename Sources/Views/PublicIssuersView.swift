import GraphStore
import SwiftUI

struct PublicIssuersView: View {
    @ObservedObject var model: AtlasAppModel

    private var qualifiedCount: Int {
        model.publicEquityCandidates.filter { $0.qualifiedSourceCount > 0 }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 12)], spacing: 12) {
                PublicIssuerMetric(title: "Candidates", value: model.publicEquityCandidates.count, systemImage: "chart.line.uptrend.xyaxis")
                PublicIssuerMetric(title: "Ticker Links", value: model.coverageStats.marketLinkedCompanyCount, systemImage: "building.columns")
                PublicIssuerMetric(title: "Catalog Companies", value: model.coverageStats.companyCount, systemImage: "building.2")
                PublicIssuerMetric(title: "Qualified Source", value: qualifiedCount, systemImage: "checkmark.seal")
                PublicIssuerMetric(title: "Evidence", value: model.coverageStats.evidenceCount, systemImage: "doc.text.magnifyingglass")
            }

            HStack(alignment: .top, spacing: 12) {
                PublicIssuerFilterBar(model: model)
                Spacer(minLength: 12)
                Button {
                    model.exportPublicIssuerResearchList()
                } label: {
                    Label("Export", systemImage: "square.and.arrow.down")
                }
                .help("Export the current public issuer research list")
            }

            List(model.publicEquityCandidates) { candidate in
                Button {
                    model.selectNode(id: candidate.entity.id)
                } label: {
                    PublicIssuerRow(candidate: candidate)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.inset)
        }
        .padding(20)
        .navigationTitle("Public Issuers")
    }
}

private struct PublicIssuerFilterBar: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                    .frame(minWidth: 150, idealWidth: 220, maxWidth: 260)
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
                    Button(shortcut.label) {
                        model.applyPublicEquityComponentFilter(shortcut.query)
                    }
                    .controlSize(.small)
                    .fixedSize()
                }
                if !model.publicEquityComponentQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button {
                        model.applyPublicEquityComponentFilter("")
                    } label: {
                        Label("Clear", systemImage: "xmark.circle")
                    }
                    .controlSize(.small)
                    .fixedSize()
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

private struct PublicIssuerRow: View {
    var candidate: PublicEquityCandidate

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "building.columns")
                .foregroundStyle(.blue)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(candidate.entity.canonicalName)
                        .font(.subheadline.weight(.semibold))
                    if let ticker = candidate.entity.ticker {
                        Badge(text: [ticker, candidate.entity.exchange].compactMap(\.self).joined(separator: " · "))
                    }
                    Badge(text: AtlasFormatters.marketCap(candidate.entity.manualMarketCapUSD))
                    Badge(text: "Score \(candidate.researchScore)")
                }

                if !candidate.componentNames.isEmpty {
                    Text(candidate.componentNames.prefix(6).joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if !candidate.rankingSignals.isEmpty {
                    Text(candidate.rankingSignals.prefix(4).joined(separator: "; "))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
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

            Spacer(minLength: 12)
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 5)
    }
}

private struct PublicIssuerMetric: View {
    var title: String
    var value: Int
    var systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.blue)
            Text(value.formatted())
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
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
