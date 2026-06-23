import CoreModels
import SwiftUI

struct EdgeInspectorView: View {
    @ObservedObject var model: AtlasAppModel
    var relationship: Relationship

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Relationship")
                        .font(.headline)
                    Text(model.relationshipLabel(relationship))
                        .font(.title3.bold())
                    Label(relationship.predicate.displayName.capitalized, systemImage: "link")
                    HStack {
                        ConfidencePill(score: relationship.confidenceScore, tier: relationship.confidenceTier)
                        Text(relationship.reviewStatus.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if relationship.predicate == .likelyRelatedTo {
                        Label("Inferred relationship", systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                    }

                    Button {
                        model.exportSelectedRelationshipEvidenceCard()
                    } label: {
                        Label("Export evidence card", systemImage: "square.and.arrow.up")
                    }
                    .help("Export a Markdown card with the source trail for this relationship")
                }

                Divider()
                EvidenceListView(details: model.evidenceDetails)
            }
            .padding()
        }
    }
}

struct ConfidencePill: View {
    var score: Int
    var tier: ConfidenceTier

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "gauge.with.dots.needle.67percent")
            Text("\(score)")
            Text(tier.displayName)
        }
        .font(.caption.bold())
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(color.opacity(0.14))
        .foregroundStyle(color)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var color: Color {
        switch tier {
        case .verifiedDirect: .green
        case .strongPublicEvidence: .blue
        case .qualifiedOrCapable: .orange
        case .weakInferred: .pink
        case .unverified: .gray
        }
    }
}
