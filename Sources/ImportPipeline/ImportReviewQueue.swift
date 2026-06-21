import CoreModels
import Foundation

public struct ImportReviewQueue: Codable, Hashable, Sendable {
    public var job: ImportJob?
    public var drafts: [ClaimDraft]

    public init(job: ImportJob? = nil, drafts: [ClaimDraft] = []) {
        self.job = job
        self.drafts = drafts
    }

    public var acceptedDrafts: [ClaimDraft] {
        drafts.filter { $0.status == .accepted }
    }

    public var pendingDrafts: [ClaimDraft] {
        drafts.filter { $0.status == .pending }
    }

    public mutating func accept(_ id: ClaimDraft.ID) {
        update(id: id, status: .accepted)
    }

    public mutating func reject(_ id: ClaimDraft.ID) {
        update(id: id, status: .rejected)
    }

    public mutating func acceptAllValid() {
        drafts = drafts.map { draft in
            var copy = draft
            if copy.validationErrors.isEmpty {
                copy.status = .accepted
            }
            return copy
        }
    }

    private mutating func update(id: ClaimDraft.ID, status: ImportDraftStatus) {
        guard let index = drafts.firstIndex(where: { $0.id == id }) else { return }
        drafts[index].status = status
    }
}
