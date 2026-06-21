import CoreModels
import Foundation

public struct EvidenceScoringItem: Codable, Hashable, Sendable {
    public var evidenceType: EvidenceType
    public var publisher: String
    public var publicationDate: Date?
    public var namesExactComponent: Bool
    public var isSelfPublished: Bool

    public init(
        evidenceType: EvidenceType,
        publisher: String,
        publicationDate: Date? = nil,
        namesExactComponent: Bool = false,
        isSelfPublished: Bool = false
    ) {
        self.evidenceType = evidenceType
        self.publisher = publisher
        self.publicationDate = publicationDate
        self.namesExactComponent = namesExactComponent
        self.isSelfPublished = isSelfPublished
    }

    public var baseScore: Int {
        switch evidenceType {
        case .regulatoryInspection:
            70
        case .companyFiling:
            65
        case .contractAnnouncement:
            65
        case .certificationRecord:
            50
        case .industryDirectory:
            40
        case .companyWebsite:
            35
        case .pressRelease:
            30
        case .genericArticle:
            20
        case .userNote:
            5
        case .demo:
            5
        }
    }

    public func isRecent(asOf: Date) -> Bool {
        guard let publicationDate else { return false }
        let months = Calendar(identifier: .gregorian).dateComponents([.month], from: publicationDate, to: asOf).month ?? Int.max
        return months >= 0 && months < 24
    }

    public var isRegulatorOrStandardsBody: Bool {
        let lower = publisher.lowercased()
        return lower.contains("nrc")
            || lower.contains("regulator")
            || lower.contains("asme")
            || lower.contains("standards")
            || lower.contains("iaea")
    }
}

public struct ConfidenceInput: Codable, Hashable, Sendable {
    public var evidenceItems: [EvidenceScoringItem]
    public var relationshipPredicate: RelationshipPredicate
    public var entityMatchQuality: MatchQuality
    public var isInferred: Bool
    public var provesDirectCustomerRelationship: Bool
    public var asOf: Date

    public init(
        evidenceItems: [EvidenceScoringItem],
        relationshipPredicate: RelationshipPredicate,
        entityMatchQuality: MatchQuality = .exact,
        isInferred: Bool = false,
        provesDirectCustomerRelationship: Bool = true,
        asOf: Date = Date()
    ) {
        self.evidenceItems = evidenceItems
        self.relationshipPredicate = relationshipPredicate
        self.entityMatchQuality = entityMatchQuality
        self.isInferred = isInferred
        self.provesDirectCustomerRelationship = provesDirectCustomerRelationship
        self.asOf = asOf
    }
}

public struct ConfidenceResult: Codable, Hashable, Sendable {
    public var score: Int
    public var tier: ConfidenceTier
    public var explanation: [String]

    public init(score: Int, tier: ConfidenceTier, explanation: [String]) {
        self.score = score
        self.tier = tier
        self.explanation = explanation
    }
}

public struct ConfidenceScorer: Sendable {
    public init() {}

    public func score(_ input: ConfidenceInput) -> ConfidenceResult {
        var explanation: [String] = []
        var score = input.evidenceItems.map(\.baseScore).max() ?? 0
        explanation.append("Base score \(score) from strongest evidence item")

        let independentPublishers = Set(input.evidenceItems.map { $0.publisher.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty })
        if independentPublishers.count >= 3 {
            score += 15
            explanation.append("+15 for three or more independent publishers")
        } else if independentPublishers.count >= 2 {
            score += 10
            explanation.append("+10 for two independent publishers")
        }

        if input.evidenceItems.contains(where: { $0.isRecent(asOf: input.asOf) }) {
            score += 5
            explanation.append("+5 for source less than 24 months old")
        }

        if input.evidenceItems.contains(where: \.isRegulatorOrStandardsBody) {
            score += 10
            explanation.append("+10 for regulator or standards body source")
        }

        if input.evidenceItems.contains(where: \.namesExactComponent) {
            score += 10
            explanation.append("+10 for exact component named")
        }

        if !input.provesDirectCustomerRelationship {
            score -= 20
            explanation.append("-20 because evidence proves capability rather than a direct customer relationship")
        }

        if input.evidenceItems.allSatisfy(\.isSelfPublished), !input.evidenceItems.isEmpty {
            score -= 10
            explanation.append("-10 because all evidence is self-published")
        }

        if input.entityMatchQuality != .exact {
            score -= 10
            explanation.append("-10 because entity match is not exact")
        }

        if input.isInferred || input.relationshipPredicate == .likelyRelatedTo {
            score -= 25
            explanation.append("-25 because the relationship is inferred")
        }

        let clamped = max(0, min(100, score))
        return ConfidenceResult(score: clamped, tier: ConfidenceTier(score: clamped), explanation: explanation)
    }
}
