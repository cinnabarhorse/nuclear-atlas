import CoreModels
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
                CompanyProfileView(entity: entity, relationships: model.selectedEntityRelationships)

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
