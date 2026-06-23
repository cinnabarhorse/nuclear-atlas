import CoreModels
import Foundation
import Utilities

struct ASMENQA1CertificationSeedDataset {
    static let scope = "asme_nqa1_certification_program"
    static let sourceID = "source:asme:nqa-1-certification-program"
    static let sourceEntityID = "source_document:asme-nqa-1-certification-program"
    static let certificationID = "certification:asme-nqa-1-quality-program-certificate"
    static let minimumRelationshipCount = 1

    var entities: [Entity]
    var certifications: [Certification]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> ASMENQA1CertificationSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()
        let sourceURL = URL(string: "https://www.asme.org/certification-accreditation/nuclear-quality-assurance-nqa1-certification")
        let source = SourceDocument(
            id: sourceID,
            title: "ASME Nuclear Quality Assurance (NQA-1) Certification",
            sourceType: .standardsBody,
            publisher: "ASME",
            accessDate: accessDate,
            url: sourceURL,
            licenseNote: "Official ASME public NQA-1 certification program metadata; source page is not bundled.",
            trustLevel: 88
        )
        let sourceEntity = Entity(
            id: sourceEntityID,
            canonicalName: "ASME NQA-1 Certification Program",
            entityType: .sourceDocument,
            countryCode: "US",
            description: "Source-document node for the ASME NQA-1 certification program.",
            nuclearExposureNote: "Standards-body context for nuclear quality assurance program certification; not a supplier claim by itself.",
            evidenceStrength: 88,
            componentCriticality: 78,
            investabilityNote: "Use this source to distinguish NQA-1 program certification from component-stamp certifications.",
            openQuestions: "Which current supplier entities have public, source-backed NQA-1 Quality Program Certificate records?"
        )
        let certification = Certification(
            id: certificationID,
            name: "ASME NQA-1 Quality Program Certificate",
            issuer: "ASME",
            description: "Certification of an organization's nuclear quality assurance program in conformance with ASME NQA-1.",
            sourceURL: sourceURL
        )
        let relationshipID = "rel:asme-nqa1:certification-program"
        let relationship = Relationship(
            id: relationshipID,
            subjectEntityID: sourceEntityID,
            predicate: .mentions,
            objectCertificationID: certificationID,
            relationshipScope: scope,
            confidenceScore: 88,
            reviewStatus: .accepted
        )
        let evidence = Evidence(
            id: "evidence:\(relationshipID)",
            relationshipID: relationshipID,
            sourceID: sourceID,
            evidenceType: .certificationRecord,
            quote: "ASME describes NQA-1 certification as third-party certification for nuclear quality assurance programs in conformance with the ASME NQA-1 standard.",
            sectionTitle: "About the ASME Nuclear Quality Assurance Program"
        )

        return ASMENQA1CertificationSeedDataset(
            entities: [sourceEntity],
            certifications: [certification],
            sources: [source],
            relationships: [relationship],
            evidence: [evidence]
        )
    }
}
