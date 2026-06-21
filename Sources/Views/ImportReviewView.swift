import CoreModels
import SwiftUI

struct ImportReviewView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        VStack(spacing: 0) {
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

            List {
                ForEach(model.reviewQueue.drafts) { draft in
                    DraftRow(
                        draft: draft,
                        onAccept: { model.acceptDraft(draft.id) },
                        onReject: { model.rejectDraft(draft.id) }
                    )
                }
            }
        }
        .navigationTitle("Import Review")
    }
}

private struct DraftRow: View {
    var draft: ClaimDraft
    var onAccept: () -> Void
    var onReject: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(draft.subjectName) \(draft.predicate.displayName) \(draft.objectName ?? draft.componentName ?? draft.certificationName ?? "target")")
                    .font(.headline)
                Text(draft.sourceTitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !draft.validationErrors.isEmpty {
                    Text(draft.validationErrors.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                if let quote = draft.quote {
                    Text(quote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button(action: onAccept) {
                Label("Accept", systemImage: "checkmark")
            }
            .disabled(!draft.validationErrors.isEmpty)
            Button(role: .destructive, action: onReject) {
                Label("Reject", systemImage: "xmark")
            }
        }
        .padding(.vertical, 5)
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
}
