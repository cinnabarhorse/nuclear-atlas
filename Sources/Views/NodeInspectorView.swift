import CoreModels
import GraphStore
import SwiftUI

struct NodeInspectorView: View {
    @ObservedObject var model: AtlasAppModel
    var entity: Entity
    @State private var thesisNote = ""
    @State private var openQuestions = ""
    @State private var tags = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CompanyProfileView(
                    entity: entity,
                    relationships: model.selectedEntityRelationships,
                    parentName: model.parentEntity(for: entity)?.canonicalName ?? model.issuerSummary(for: entity)?.targetLabel,
                    showsRelationshipSections: false
                )

                TickerResearchTrailView(model: model, entity: entity)

                Button {
                    model.exportSelectedCompanyResearchCard()
                } label: {
                    Label("Export research card", systemImage: "square.and.arrow.up")
                }
                .help("Export a Markdown research card for this company")

                EvidenceListView(title: "Evidence Sorted by Strength", details: model.selectedEntityEvidenceDetails)

                if !model.selectedEntityRelationships.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Evidence-Backed Relationships")
                            .font(.headline)
                        ForEach(model.selectedEntityRelationships) { summary in
                            Button {
                                model.selectEdge(id: summary.id)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(summary.targetLabel)
                                            .font(.subheadline.bold())
                                        Text("\(summary.isOutgoing ? "Outgoing" : "Incoming") · \(summary.predicate.displayName) · \(summary.evidenceCount) source rows")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    ConfidencePill(score: summary.confidenceScore, tier: summary.confidenceTier)
                                }
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Watchlist Note")
                        .font(.headline)
                    TextEditor(text: $thesisNote)
                        .frame(minHeight: 78)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
                    Text("Open Questions")
                        .font(.subheadline)
                    TextEditor(text: $openQuestions)
                        .frame(minHeight: 62)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
                    TextField("Tags", text: $tags)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        model.saveWatchlist(
                            entityID: entity.id,
                            thesisNote: thesisNote,
                            openQuestions: openQuestions,
                            tags: tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        )
                    } label: {
                        Label("Save watchlist item", systemImage: "bookmark")
                    }
                }
            }
            .padding()
        }
        .onAppear(perform: loadExistingNote)
        .onChange(of: entity.id) {
            loadExistingNote()
        }
    }

    private func loadExistingNote() {
        if let detail = model.watchlist.first(where: { $0.entity.id == entity.id }) {
            thesisNote = detail.item.thesisNote
            openQuestions = detail.item.openQuestions
            tags = detail.item.userTags.joined(separator: ", ")
        } else {
            thesisNote = entity.investabilityNote ?? ""
            openQuestions = entity.openQuestions ?? ""
            tags = entity.publicStatus == .public ? "public" : ""
        }
    }
}

private struct TickerResearchTrailView: View {
    @ObservedObject var model: AtlasAppModel
    var entity: Entity

    private var issuerSummary: RelationshipSummary? {
        model.issuerSummary(for: entity)
    }

    private var parentEntity: Entity? {
        model.parentEntity(for: entity)
    }

    private var components: [RelationshipSummary] {
        model.selectedEntityRelationships.filter { summary in
            summary.targetKind == .component
                && [.suppliesComponent, .listedCapability, .mentions].contains(summary.predicate)
        }
    }

    private var projects: [RelationshipSummary] {
        model.selectedEntityRelationships.filter { summary in
            [.reactorProject, .reactorDesign].contains(summary.targetKind)
                && [.participatesInProject, .usesReactorDesign, .likelyRelatedTo].contains(summary.predicate)
        }
    }

    private var certifications: [RelationshipSummary] {
        model.selectedEntityRelationships.filter { summary in
            summary.targetKind == .certification && summary.predicate == .certifiedFor
        }
    }

    private var partners: [RelationshipSummary] {
        model.selectedEntityRelationships.filter { summary in
            [.company, .subsidiary, .facility].contains(summary.targetKind)
                && [.suppliesTo, .contractedBy, .owns, .operates, .inspectedBy, .mentions].contains(summary.predicate)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(entity.ticker == nil && entity.entityType != .security ? "Research Trail" : "Ticker Research Trail")
                .font(.headline)

            if let parentEntity {
                TrailNavigationButton(
                    title: parentEntity.canonicalName,
                    subtitle: "Parent company",
                    systemImage: "arrow.up.right.square"
                ) {
                    model.selectNode(id: parentEntity.id)
                }
            } else if let issuerSummary {
                TrailNavigationButton(
                    title: issuerSummary.targetLabel,
                    subtitle: "Issuer relationship · confidence \(issuerSummary.confidenceScore)",
                    systemImage: "building.columns"
                ) {
                    model.selectNode(id: issuerSummary.targetID)
                }
            }

            TrailRelationshipGroup(
                title: "Components",
                systemImage: "shippingbox",
                relationships: components,
                model: model
            )
            TrailRelationshipGroup(
                title: "Projects",
                systemImage: "atom",
                relationships: projects,
                model: model
            )
            TrailRelationshipGroup(
                title: "Certifications",
                systemImage: "checkmark.seal",
                relationships: certifications,
                model: model
            )
            TrailRelationshipGroup(
                title: "Partners",
                systemImage: "link",
                relationships: partners,
                model: model
            )

            if let evidence = model.selectedEntityEvidenceDetails.first {
                VStack(alignment: .leading, spacing: 3) {
                    Label("Latest Evidence", systemImage: "doc.text.magnifyingglass")
                        .font(.caption.bold())
                    Text(evidence.source.title)
                        .font(.caption)
                        .lineLimit(2)
                    Text("\(evidence.source.publisher) · trust \(evidence.source.trustLevel)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(8)
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(.quaternary)
                }
            }
        }
    }
}

private struct TrailRelationshipGroup: View {
    var title: String
    var systemImage: String
    var relationships: [RelationshipSummary]
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        if !relationships.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Label(title, systemImage: systemImage)
                    .font(.caption.bold())
                ForEach(relationships.prefix(4)) { summary in
                    Button {
                        model.selectEdge(id: summary.id)
                    } label: {
                        HStack(spacing: 8) {
                            Text(summary.targetLabel)
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Text("\(summary.confidenceScore)")
                                .font(.caption2.bold())
                            Label("\(summary.evidenceCount)", systemImage: "doc.text")
                                .labelStyle(.titleAndIcon)
                        }
                        .font(.caption)
                    }
                    .buttonStyle(.plain)
                    .help("Open source trail for \(summary.targetLabel)")
                }
            }
            .padding(8)
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(.quaternary)
            }
        }
    }
}

private struct TrailNavigationButton: View {
    var title: String
    var subtitle: String
    var systemImage: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption.bold())
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(8)
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(.quaternary)
            }
        }
        .buttonStyle(.plain)
        .help("Open \(title)")
    }
}
