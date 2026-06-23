import CoreModels
import Foundation
import Utilities

struct DemoDataset {
    var entities: [Entity]
    var components: [Component]
    var certifications: [Certification]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]
    var watchlist: [WatchlistItem]

    static func make() -> DemoDataset {
        let accessDate = DateParsing.date("2026-01-15") ?? Date()
        let demoURL = URL(string: "https://example.invalid/nuclear-supply-atlas/synthetic-demo-source")
        let source = SourceDocument(
            id: "source:demo:synthetic-not-public-fact",
            title: "Synthetic demo data - not a public supplier claim",
            sourceType: .demo,
            publisher: "Nuclear Supply Atlas demo dataset",
            accessDate: accessDate,
            url: demoURL,
            licenseNote: "Synthetic metadata for app demonstration only.",
            trustLevel: 5
        )

        let forging = Component(id: "component:large-forgings", name: "Large forgings", systemArea: "Primary components", description: "Heavy forged parts used in pressure boundary and rotating equipment supply chains.")
        let valves = Component(id: "component:nuclear-grade-valves", name: "Nuclear-grade valves", systemArea: "Balance of plant")
        let testing = Component(id: "component:qualification-testing", name: "Qualification testing", systemArea: "Quality assurance")
        let iAndC = Component(id: "component:instrumentation-and-control", name: "Instrumentation and control", systemArea: "Control systems")

        let nqa1 = Certification(
            id: "certification:nqa-1-quality-program",
            name: "NQA-1 quality program",
            issuer: "ASME",
            description: "Quality assurance program signal used in nuclear supply chain qualification."
        )

        let atlasForge = Entity(
            id: "company:atlas-forge-works",
            canonicalName: "Atlas Forge Works",
            entityType: .company,
            countryCode: "US",
            publicStatus: .public,
            ticker: "AFW",
            exchange: "DEMO",
            description: "Synthetic public company used to demonstrate component exposure and evidence-backed edges.",
            nuclearExposureNote: "Demo exposure to large forging bottlenecks.",
            bottleneckScore: 72,
            evidenceStrength: 55,
            componentCriticality: 80,
            manualMarketCapUSD: 2_400_000_000,
            investabilityNote: "Synthetic watchlist example only; not an investment recommendation.",
            openQuestions: "Which real public documents would support a similar claim?"
        )
        let isotopeValve = Entity(
            id: "company:isotope-valve-systems",
            canonicalName: "Isotope Valve Systems",
            entityType: .company,
            countryCode: "CA",
            publicStatus: .private,
            description: "Synthetic private supplier for valve capability filtering."
        )
        let northstarUtility = Entity(
            id: "company:northstar-utility",
            canonicalName: "Northstar Utility",
            entityType: .company,
            countryCode: "US",
            publicStatus: .public,
            ticker: "NSU",
            exchange: "DEMO",
            description: "Synthetic utility node used to demonstrate project relationships.",
            manualMarketCapUSD: 900_000_000
        )
        let harborProject = Entity(
            id: "reactor_project:harbor-smr-demonstration",
            canonicalName: "Harbor SMR Demonstration",
            entityType: .reactorProject,
            countryCode: "US",
            publicStatus: .unknown,
            description: "Synthetic reactor project for graph pathfinding demonstrations."
        )
        let qualityLab = Entity(
            id: "company:quality-audit-lab",
            canonicalName: "Quality Audit Lab",
            entityType: .facility,
            countryCode: "US",
            publicStatus: .private,
            description: "Synthetic facility used to demonstrate certification and inspection-style evidence."
        )

        let relationships = [
            Relationship(
                id: "rel:demo:atlas-forge-large-forgings",
                subjectEntityID: atlasForge.id,
                predicate: .suppliesComponent,
                objectComponentID: forging.id,
                relationshipScope: "demo",
                confidenceScore: 55,
                reviewStatus: .accepted
            ),
            Relationship(
                id: "rel:demo:isotope-valves-capability",
                subjectEntityID: isotopeValve.id,
                predicate: .listedCapability,
                objectComponentID: valves.id,
                relationshipScope: "demo",
                confidenceScore: 45,
                reviewStatus: .accepted
            ),
            Relationship(
                id: "rel:demo:northstar-harbor-project",
                subjectEntityID: northstarUtility.id,
                predicate: .participatesInProject,
                objectEntityID: harborProject.id,
                relationshipScope: "demo",
                confidenceScore: 65,
                reviewStatus: .accepted
            ),
            Relationship(
                id: "rel:demo:quality-lab-nqa1",
                subjectEntityID: qualityLab.id,
                predicate: .certifiedFor,
                objectCertificationID: nqa1.id,
                relationshipScope: "demo",
                confidenceScore: 55,
                reviewStatus: .accepted
            ),
            Relationship(
                id: "rel:demo:atlas-forge-harbor-inferred",
                subjectEntityID: atlasForge.id,
                predicate: .likelyRelatedTo,
                objectEntityID: harborProject.id,
                relationshipScope: "demo",
                confidenceScore: 20,
                reviewStatus: .unreviewed
            ),
            Relationship(
                id: "rel:demo:quality-lab-testing",
                subjectEntityID: qualityLab.id,
                predicate: .suppliesComponent,
                objectComponentID: testing.id,
                relationshipScope: "demo",
                confidenceScore: 52,
                reviewStatus: .accepted
            ),
            Relationship(
                id: "rel:demo:northstar-ic",
                subjectEntityID: northstarUtility.id,
                predicate: .mentions,
                objectComponentID: iAndC.id,
                relationshipScope: "demo",
                confidenceScore: 35,
                reviewStatus: .accepted
            )
        ]

        let evidence = relationships
            .filter { $0.id != "rel:demo:atlas-forge-harbor-inferred" }
            .map { relationship in
                Evidence(
                    id: "evidence:\(relationship.id)",
                    relationshipID: relationship.id,
                    sourceID: source.id,
                    evidenceType: .demo,
                    quote: "Synthetic demo claim for UI, import, confidence, and evidence-panel testing."
                )
            }

        let watchlist = [
            WatchlistItem(
                id: Slug.watchlistID(entityID: atlasForge.id),
                entityID: atlasForge.id,
                thesisNote: "Demo item: large forgings can become a visible bottleneck in nuclear buildout research.",
                openQuestions: "Replace this with public evidence before using a real claim.",
                userTags: ["demo", "forgings", "public"]
            )
        ]

        return DemoDataset(
            entities: [atlasForge, isotopeValve, northstarUtility, harborProject, qualityLab],
            components: [forging, valves, testing, iAndC],
            certifications: [nqa1],
            sources: [source],
            relationships: relationships,
            evidence: evidence,
            watchlist: watchlist
        )
    }
}
