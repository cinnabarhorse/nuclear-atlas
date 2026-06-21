import CoreModels
import SwiftUI

struct CompanyProfileView: View {
    var entity: Entity

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(entity.canonicalName)
                    .font(.title2.bold())
                Spacer()
                Text(entity.publicStatus.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.quaternary)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            if let description = entity.description {
                Text(description)
                    .foregroundStyle(.secondary)
            }

            InfoGrid(rows: [
                ("Type", entity.entityType.displayName.capitalized),
                ("Country", entity.countryCode ?? "Unknown"),
                ("Ticker", entity.ticker ?? "None"),
                ("Exchange", entity.exchange ?? "None"),
                ("Bottleneck", entity.bottleneckScore.map(String.init) ?? "Unknown"),
                ("Evidence", entity.evidenceStrength.map(String.init) ?? "Unknown"),
                ("Criticality", entity.componentCriticality.map(String.init) ?? "Unknown")
            ])

            if let note = entity.nuclearExposureNote {
                LabeledContent("Exposure") {
                    Text(note)
                }
            }
            if let investabilityNote = entity.investabilityNote {
                LabeledContent("Investor note") {
                    Text(investabilityNote)
                }
            }
        }
    }
}

struct InfoGrid: View {
    var rows: [(String, String)]

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 6) {
            ForEach(rows, id: \.0) { row in
                GridRow {
                    Text(row.0)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(row.1)
                        .font(.caption)
                        .lineLimit(2)
                }
            }
        }
    }
}
