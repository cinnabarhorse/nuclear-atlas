import CoreModels
import SwiftUI

struct CompanyDirectoryView: View {
    @ObservedObject var model: AtlasAppModel
    @State private var query = ""
    @State private var selectedStatus = "any"
    @State private var tickerOnly = false

    private var companies: [Entity] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return model.allEntities
            .filter { $0.entityType == .company }
            .filter { entity in
                selectedStatus == "any" || entity.publicStatus.rawValue == selectedStatus
            }
            .filter { entity in
                !tickerOnly || entity.ticker?.isEmpty == false
            }
            .filter { entity in
                guard !needle.isEmpty else { return true }
                return [
                    entity.canonicalName,
                    entity.ticker,
                    entity.exchange,
                    entity.countryCode,
                    entity.nuclearExposureNote
                ]
                    .compactMap(\.self)
                    .joined(separator: " ")
                    .lowercased()
                    .contains(needle)
            }
            .sorted { lhs, rhs in
                if lhs.publicStatus != rhs.publicStatus {
                    return lhs.publicStatus == .public
                }
                return lhs.canonicalName.localizedStandardCompare(rhs.canonicalName) == .orderedAscending
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                CoverageMetric(title: "Catalog Companies", value: model.coverageStats.companyCount, systemImage: "building.2")
                CoverageMetric(title: "Ticker Links", value: model.coverageStats.marketLinkedCompanyCount, systemImage: "chart.line.uptrend.xyaxis")
                CoverageMetric(title: "Evidence", value: model.coverageStats.evidenceCount, systemImage: "doc.text.magnifyingglass")
                CoverageMetric(title: "Sources", value: model.coverageStats.sourceCount, systemImage: "link")
            }

            HStack(spacing: 10) {
                TextField("Search companies", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 220)

                Picker("Status", selection: $selectedStatus) {
                    Text("Any").tag("any")
                    ForEach(PublicStatus.allCases, id: \.rawValue) { status in
                        Text(status.displayName).tag(status.rawValue)
                    }
                }
                .frame(width: 170)

                Toggle("Ticker", isOn: $tickerOnly)
                    .toggleStyle(.checkbox)

                Spacer()

                Text("\(companies.count.formatted()) shown")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            List(companies) { company in
                Button {
                    model.selectNode(id: company.id)
                } label: {
                    CompanyDirectoryRow(company: company)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.inset)
        }
        .padding(20)
        .navigationTitle("Companies")
    }
}

private struct CompanyDirectoryRow: View {
    var company: Entity

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: company.publicStatus == .public ? "building.columns" : "building.2")
                .foregroundStyle(company.publicStatus == .public ? .blue : .secondary)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 4) {
                Text(company.canonicalName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                if let note = company.nuclearExposureNote, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 12)

            HStack(spacing: 6) {
                if let ticker = company.ticker, !ticker.isEmpty {
                    Badge(text: [ticker, company.exchange].compactMap(\.self).joined(separator: " · "))
                }
                if let country = company.countryCode, !country.isEmpty {
                    Badge(text: country)
                }
                Badge(text: company.publicStatus.displayName)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct CoverageMetric: View {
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
