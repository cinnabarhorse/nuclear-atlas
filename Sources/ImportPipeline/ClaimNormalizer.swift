import CoreModels
import Foundation
import Scoring
import Utilities

public struct ClaimNormalizer: Sendable {
    public var scorer: ConfidenceScorer
    public var accessDate: Date

    public init(scorer: ConfidenceScorer = ConfidenceScorer(), accessDate: Date = Date()) {
        self.scorer = scorer
        self.accessDate = accessDate
    }

    public func normalize(_ draft: ClaimDraft) -> NormalizedClaim {
        let subjectType = draft.subjectEntityType ?? .company
        let subjectID = draft.subjectEntityID ?? Slug.entityID(name: draft.subjectName, type: subjectType)
        let subject = Entity(
            id: subjectID,
            canonicalName: draft.subjectName,
            entityType: subjectType,
            publicStatus: draft.subjectPublicStatus ?? .unknown,
            ticker: draft.subjectTicker,
            exchange: draft.subjectExchange
        )

        let objectEntity: Entity? = draft.objectName.map { name in
            let type = draft.objectEntityType ?? entityType(from: draft.objectEntityID) ?? .company
            return Entity(
                id: draft.objectEntityID ?? Slug.entityID(name: name, type: type),
                canonicalName: name,
                entityType: type,
                publicStatus: draft.objectPublicStatus ?? .unknown,
                ticker: draft.objectTicker,
                exchange: draft.objectExchange
            )
        }
        let component: Component? = draft.componentName.map { name in
            Component(id: draft.componentID ?? Slug.componentID(name: name), name: name)
        }
        let certification: Certification? = draft.certificationName.map { name in
            Certification(id: draft.certificationID ?? Slug.certificationID(name: name), name: name)
        }

        let source = SourceDocument(
            id: Slug.sourceID(title: draft.sourceTitle, url: draft.sourceURL),
            title: draft.sourceTitle,
            sourceType: sourceType(for: draft.evidenceType),
            publisher: draft.publisher,
            accessDate: accessDate,
            url: draft.sourceURL,
            trustLevel: trustLevel(for: draft.evidenceType, publisher: draft.publisher)
        )

        let targetID = objectEntity?.id ?? component?.id ?? certification?.id ?? draft.objectName ?? draft.componentName ?? draft.certificationName
        let score: Int
        if let provided = draft.confidenceScore {
            score = max(0, min(100, provided))
        } else {
            let scoringItem = EvidenceScoringItem(
                evidenceType: draft.evidenceType,
                publisher: draft.publisher,
                namesExactComponent: component != nil,
                isSelfPublished: draft.evidenceType == .companyWebsite || draft.evidenceType == .pressRelease
            )
            score = scorer.score(ConfidenceInput(
                evidenceItems: [scoringItem],
                relationshipPredicate: draft.predicate,
                entityMatchQuality: .exact,
                isInferred: draft.predicate == .likelyRelatedTo,
                provesDirectCustomerRelationship: ![.listedCapability, .certifiedFor, .suppliesComponent, .likelyRelatedTo].contains(draft.predicate)
            )).score
        }

        let relationshipID = Slug.relationshipID(
            subjectID: subject.id,
            predicate: draft.predicate,
            objectID: targetID,
            sourceID: source.id
        )
        let relationship = Relationship(
            id: relationshipID,
            subjectEntityID: subject.id,
            predicate: draft.predicate,
            objectEntityID: objectEntity?.id,
            objectComponentID: component?.id,
            objectCertificationID: certification?.id,
            objectText: targetID == nil ? draft.objectName : nil,
            relationshipScope: "imported",
            confidenceScore: score,
            reviewStatus: .accepted
        )

        let evidence = Evidence(
            id: Slug.evidenceID(relationshipID: relationshipID, sourceID: source.id),
            relationshipID: relationshipID,
            sourceID: source.id,
            evidenceType: draft.evidenceType,
            quote: draft.quote
        )

        return NormalizedClaim(id: draft.id, subject: subject, objectEntity: objectEntity, component: component, certification: certification, relationship: relationship, source: source, evidence: evidence)
    }

    private func sourceType(for evidenceType: EvidenceType) -> SourceType {
        switch evidenceType {
        case .regulatoryInspection:
            .regulator
        case .companyFiling:
            .filing
        case .contractAnnouncement, .pressRelease:
            .pressRelease
        case .certificationRecord:
            .standardsBody
        case .industryDirectory:
            .directory
        case .companyWebsite:
            .companyWebsite
        case .genericArticle:
            .article
        case .userNote:
            .userNote
        case .demo:
            .demo
        }
    }

    private func trustLevel(for evidenceType: EvidenceType, publisher: String) -> Int {
        if publisher.lowercased().contains("nrc") || publisher.lowercased().contains("asme") {
            return 90
        }
        switch evidenceType {
        case .regulatoryInspection, .companyFiling, .contractAnnouncement:
            return 85
        case .certificationRecord:
            return 80
        case .industryDirectory:
            return 60
        case .companyWebsite, .pressRelease:
            return 50
        case .genericArticle:
            return 35
        case .userNote, .demo:
            return 5
        }
    }

    private func entityType(from id: String?) -> EntityType? {
        guard let prefix = id?.split(separator: ":", maxSplits: 1).first else {
            return nil
        }
        return EntityType(rawValue: String(prefix))
    }
}
