import CoreModels
import SwiftUI

struct ImportReviewView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(spacing: 0) {
            header

            List {
                Section("Claim Drafts") {
                    if model.reviewQueue.drafts.isEmpty {
                        ContentUnavailableView("No claim drafts", systemImage: "tray")
                    } else {
                        ForEach($model.reviewQueue.drafts) { $draft in
                            DraftRow(
                                draft: $draft,
                                validationErrors: model.validationErrors(for: draft)
                            )
                        }
                    }
                }

                Section("Duplicate Merge") {
                    DuplicateMergeTool(model: model)
                }
            }
        }
        .navigationTitle("Import Review")
    }

    private var header: some View {
        HStack {
            if let job = model.reviewQueue.job {
                Label(job.fileName, systemImage: "doc")
                Text(job.summary)
                    .foregroundStyle(.secondary)
            } else {
                Label("No import loaded", systemImage: "tray")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                model.acceptAllDrafts()
            } label: {
                Label("Accept valid", systemImage: "checkmark.circle")
            }
            Button {
                model.commitAcceptedDrafts()
            } label: {
                Label("Write accepted", systemImage: "externaldrive.badge.checkmark")
            }
            .disabled(model.reviewQueue.acceptedDrafts.isEmpty)
        }
        .padding(12)
        .background(.bar)
    }
}

private struct DraftRow: View {
    @Binding var draft: ClaimDraft
    var validationErrors: [String]
    @State private var expanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
                field("Subject") {
                    TextField("Company or entity", text: $draft.subjectName)
                }
                field("Predicate") {
                    Picker("Predicate", selection: $draft.predicate) {
                        ForEach(RelationshipPredicate.allCases, id: \.self) { predicate in
                            Text(predicate.displayName).tag(predicate)
                        }
                    }
                    .labelsHidden()
                }
                field("Object entity") {
                    TextField("Customer, partner, project", text: optionalText(\.objectName))
                }
                field("Component") {
                    TextField("Component category", text: optionalText(\.componentName))
                }
                field("Certification") {
                    TextField("Certification", text: optionalText(\.certificationName))
                }
                field("Source") {
                    TextField("Source title", text: $draft.sourceTitle)
                }
                field("URL") {
                    TextField("Source URL", text: sourceURLText)
                }
                field("Publisher") {
                    TextField("Publisher", text: $draft.publisher)
                }
                field("Evidence type") {
                    Picker("Evidence type", selection: $draft.evidenceType) {
                        ForEach(EvidenceType.allCases, id: \.self) { evidenceType in
                            Text(evidenceType.displayName).tag(evidenceType)
                        }
                    }
                    .labelsHidden()
                }
                field("Confidence") {
                    Stepper(value: confidenceScore, in: 0...100) {
                        Text("\(draft.confidenceScore ?? 50)")
                    }
                }
                field("Quote") {
                    TextField("Evidence excerpt", text: optionalText(\.quote), axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .padding(.top, 8)

            if !validationErrors.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(validationErrors, id: \.self) { error in
                        Label(error, systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                .padding(.top, 8)
            }

            HStack {
                Button {
                    draft.validationErrors = validationErrors
                    draft.status = validationErrors.isEmpty ? .accepted : .error
                } label: {
                    Label("Accept", systemImage: "checkmark")
                }
                .disabled(!validationErrors.isEmpty)

                Button(role: .destructive) {
                    draft.status = .rejected
                } label: {
                    Label("Reject", systemImage: "xmark")
                }

                Spacer()
            }
            .padding(.top, 8)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(draft.subjectName) \(draft.predicate.displayName) \(targetLabel)")
                        .font(.headline)
                    Text(draft.sourceTitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(draft.status.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                    .font(.caption)
                    .foregroundStyle(color)
            }
        }
        .padding(.vertical, 5)
    }

    private var targetLabel: String {
        draft.objectName ?? draft.componentName ?? draft.certificationName ?? "target"
    }

    private var icon: String {
        switch draft.status {
        case .pending: "clock"
        case .accepted: "checkmark.circle.fill"
        case .rejected: "xmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        }
    }

    private var color: Color {
        switch draft.status {
        case .pending: .secondary
        case .accepted: .green
        case .rejected: .red
        case .error: .orange
        }
    }

    private var sourceURLText: Binding<String> {
        Binding(
            get: { draft.sourceURL?.absoluteString ?? "" },
            set: { value in
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                draft.sourceURL = trimmed.isEmpty ? nil : URL(string: trimmed)
            }
        )
    }

    private var confidenceScore: Binding<Int> {
        Binding(
            get: { draft.confidenceScore ?? 50 },
            set: { draft.confidenceScore = $0 }
        )
    }

    private func optionalText(_ keyPath: WritableKeyPath<ClaimDraft, String?>) -> Binding<String> {
        Binding(
            get: { draft[keyPath: keyPath] ?? "" },
            set: { value in
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                draft[keyPath: keyPath] = trimmed.isEmpty ? nil : trimmed
            }
        )
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        GridRow {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }
}

private struct DuplicateMergeTool: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        if model.duplicateCandidates.isEmpty {
            Label("No duplicate candidates detected", systemImage: "checkmark.circle")
                .foregroundStyle(.secondary)
        } else {
            ForEach(model.duplicateCandidates) { candidate in
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(candidate.primary.canonicalName)
                            .font(.headline)
                        Text("Merge \(candidate.duplicate.canonicalName) into this record")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(candidate.reason)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                    Button {
                        model.mergeDuplicate(primaryID: candidate.primary.id, duplicateID: candidate.duplicate.id)
                    } label: {
                        Label("Merge", systemImage: "arrow.triangle.merge")
                    }
                }
            }
        }
    }
}
