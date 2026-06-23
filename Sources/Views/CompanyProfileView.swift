import CoreModels
import GraphStore
import SwiftUI

struct CompanyProfileView: View {
    var entity: Entity
    var relationships: [RelationshipSummary] = []
    var parentName: String?
    var showsRelationshipSections = true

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

            InfoGrid(rows: infoRows)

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

            if showsRelationshipSections {
                if !components.isEmpty {
                    ProfileSection(title: "Components and Services", items: components)
                }
                if !certifications.isEmpty {
                    ProfileSection(title: "Certifications", items: certifications)
                }
                if !partners.isEmpty {
                    ProfileSection(title: "Known Partners and Customers", items: partners)
                }
                if !projects.isEmpty {
                    ProfileSection(title: "Mentioned Projects", items: projects)
                }
            }
        }
    }

    private var infoRows: [(String, String)] {
        [
            ("Type", entity.entityType.displayName.capitalized),
            ("Country", entity.countryCode ?? "Unknown"),
            ("Ticker", entity.ticker ?? "None"),
            ("Exchange", entity.exchange ?? "None"),
            ("Parent / issuer", parentName ?? "None"),
            ("Manual market cap", AtlasFormatters.marketCap(entity.manualMarketCapUSD)),
            ("Bottleneck", entity.bottleneckScore.map(String.init) ?? "Unknown"),
            ("Evidence", entity.evidenceStrength.map(String.init) ?? "Unknown"),
            ("Criticality", entity.componentCriticality.map(String.init) ?? "Unknown")
        ]
    }

    private var components: [String] {
        relationshipLabels(types: [.component], predicates: [.suppliesComponent, .listedCapability, .mentions])
    }

    private var certifications: [String] {
        relationshipLabels(types: [.certification], predicates: [.certifiedFor])
    }

    private var partners: [String] {
        relationshipLabels(types: [.company, .subsidiary, .facility], predicates: [.suppliesTo, .contractedBy, .owns, .operates, .inspectedBy])
    }

    private var projects: [String] {
        relationshipLabels(types: [.reactorProject, .reactorDesign], predicates: [.participatesInProject, .usesReactorDesign, .likelyRelatedTo])
    }

    private func relationshipLabels(types: Set<EntityType>, predicates: Set<RelationshipPredicate>) -> [String] {
        relationships
            .filter { types.contains($0.targetKind) && predicates.contains($0.predicate) }
            .map { "\($0.targetLabel) · \($0.predicate.displayName) · \($0.confidenceScore)" }
    }
}

private struct ProfileSection: View {
    var title: String
    var items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            ForEach(items, id: \.self) { item in
                Label(item, systemImage: "smallcircle.filled.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
