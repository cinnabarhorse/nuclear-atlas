import CoreModels
import Foundation
import Utilities

struct ReactorProjectSeedDataset {
    static let scope = "reactor_project_seed"
    static let minimumRelationshipCount = relationshipDefinitions.count

    var entities: [Entity]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> ReactorProjectSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()

        let entities: [Entity] = [
            Entity(
                id: "reactor_design:ap1000",
                canonicalName: "AP1000",
                entityType: .reactorDesign,
                countryCode: "US",
                description: "Westinghouse pressurized water reactor design used by Vogtle Units 3 and 4.",
                nuclearExposureNote: "Reactor-design node for tracing company and project relationships; not a revenue or investment signal by itself.",
                evidenceStrength: 90,
                componentCriticality: 85,
                investabilityNote: "Useful anchor for AP1000 supply-chain research paths.",
                openQuestions: "Which public filings or project documents name current AP1000 component suppliers?"
            ),
            Entity(
                id: "reactor_design:epr",
                canonicalName: "EPR",
                entityType: .reactorDesign,
                countryCode: "FR",
                description: "European Pressurized Reactor design used as a project/design anchor for Sizewell C.",
                nuclearExposureNote: "Reactor-design node for tracing EPR project participants; not a revenue or investment signal by itself.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Useful anchor for EPR supply-chain and project exposure research paths.",
                openQuestions: "Which public documents identify Sizewell C sub-tier suppliers and component scopes?"
            ),
            Entity(
                id: "reactor_design:bwrx-300",
                canonicalName: "BWRX-300",
                entityType: .reactorDesign,
                countryCode: "US",
                description: "GE Hitachi small modular reactor design used as a project/design anchor for Darlington SMR.",
                nuclearExposureNote: "Reactor-design node for tracing SMR project participants; not a revenue or investment signal by itself.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Useful anchor for BWRX-300 supply-chain and project exposure research paths.",
                openQuestions: "Which public documents identify BWRX-300 component suppliers and module fabrication scopes?"
            ),
            Entity(
                id: "reactor_design:natrium",
                canonicalName: "Natrium",
                entityType: .reactorDesign,
                countryCode: "US",
                description: "TerraPower advanced reactor design used as a project/design anchor for Kemmerer Unit 1.",
                nuclearExposureNote: "Reactor-design node for tracing Natrium project participants; not a revenue or investment signal by itself.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Useful anchor for Natrium supply-chain and project exposure research paths.",
                openQuestions: "Which public documents identify Natrium component suppliers and licensed scope boundaries?"
            ),
            Entity(
                id: "reactor_project:vogtle-unit-3",
                canonicalName: "Vogtle Unit 3",
                entityType: .reactorProject,
                countryCode: "US",
                description: "Plant Vogtle Unit 3 nuclear project in Georgia.",
                nuclearExposureNote: "Named reactor-project anchor for source-backed AP1000 supply-chain relationships.",
                evidenceStrength: 90,
                componentCriticality: 85,
                investabilityNote: "Project node helps connect suppliers, owners, operators, and reactor design evidence.",
                openQuestions: "Which suppliers beyond the starter relationships have public project-specific evidence?"
            ),
            Entity(
                id: "reactor_project:vogtle-unit-4",
                canonicalName: "Vogtle Unit 4",
                entityType: .reactorProject,
                countryCode: "US",
                description: "Plant Vogtle Unit 4 nuclear project in Georgia.",
                nuclearExposureNote: "Named reactor-project anchor for source-backed AP1000 supply-chain relationships.",
                evidenceStrength: 90,
                componentCriticality: 85,
                investabilityNote: "Project node helps connect suppliers, owners, operators, and reactor design evidence.",
                openQuestions: "Which suppliers beyond the starter relationships have public project-specific evidence?"
            ),
            Entity(
                id: "reactor_project:sizewell-c",
                canonicalName: "Sizewell C",
                entityType: .reactorProject,
                countryCode: "GBR",
                description: "United Kingdom new nuclear project using two EPR units.",
                nuclearExposureNote: "Named reactor-project anchor for source-backed EPR project relationships.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Project node helps connect developers, shareholders, and reactor design evidence.",
                openQuestions: "Which public documents identify Sizewell C package awards and named suppliers?"
            ),
            Entity(
                id: "reactor_project:darlington-smr",
                canonicalName: "Darlington SMR",
                entityType: .reactorProject,
                countryCode: "CAN",
                description: "Ontario Power Generation small modular reactor project at Darlington using BWRX-300 technology.",
                nuclearExposureNote: "Named reactor-project anchor for source-backed BWRX-300 project relationships.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Project node helps connect developers, constructors, and reactor design evidence.",
                openQuestions: "Which public documents identify Darlington SMR sub-tier suppliers and fabrication scopes?"
            ),
            Entity(
                id: "reactor_project:kemmerer-unit-1",
                canonicalName: "Kemmerer Unit 1",
                entityType: .reactorProject,
                countryCode: "US",
                description: "Wyoming Natrium demonstration project associated with TerraPower.",
                nuclearExposureNote: "Named reactor-project anchor for source-backed Natrium project relationships.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Project node helps connect advanced-reactor developer and EPC evidence.",
                openQuestions: "Which public documents identify Kemmerer Unit 1 equipment suppliers and licensed safety-related scopes?"
            ),
            Entity(
                id: "company:southern-company",
                canonicalName: "Southern Company",
                entityType: .company,
                countryCode: "US",
                publicStatus: .public,
                ticker: "SO",
                exchange: "NYSE",
                description: "Public utility holding company connected to Plant Vogtle through subsidiaries.",
                nuclearExposureNote: "Parent-company context for Vogtle ownership and operation research.",
                evidenceStrength: 80,
                investabilityNote: "Public parent exposure context only; this app does not calculate valuation or make recommendations.",
                openQuestions: "How much nuclear project exposure is material relative to the parent company's overall utility business?"
            ),
            Entity(
                id: "subsidiary:georgia-power",
                canonicalName: "Georgia Power",
                entityType: .subsidiary,
                countryCode: "US",
                publicStatus: .subsidiary,
                parentEntityID: "company:southern-company",
                description: "Southern Company subsidiary and Plant Vogtle co-owner.",
                nuclearExposureNote: "Subsidiary project-owner context for Plant Vogtle research.",
                evidenceStrength: 80,
                investabilityNote: "Subsidiary relationship helps map project exposure to a public parent.",
                openQuestions: "Which public filings break down project ownership, cost recovery, and operating exposure?"
            ),
            Entity(
                id: "subsidiary:southern-nuclear",
                canonicalName: "Southern Nuclear",
                entityType: .subsidiary,
                countryCode: "US",
                publicStatus: .subsidiary,
                parentEntityID: "company:southern-company",
                description: "Southern Company subsidiary that operates Plant Vogtle.",
                nuclearExposureNote: "Operator context for Plant Vogtle research.",
                evidenceStrength: 80,
                investabilityNote: "Operator relationship helps separate plant operation from supplier capability evidence.",
                openQuestions: "Which public documents connect specific vendors to operator-managed scopes?"
            ),
            Entity(
                id: "company:doosan-enerbility",
                canonicalName: "Doosan Enerbility",
                entityType: .company,
                countryCode: "KOR",
                description: "Named in public Vogtle reactor vessel placement evidence.",
                nuclearExposureNote: "Project-specific component fabrication evidence for AP1000 pathfinding; not a current revenue estimate.",
                evidenceStrength: 90,
                componentCriticality: 85,
                investabilityNote: "Useful supplier node for reactor-vessel and AP1000 project path research.",
                openQuestions: "Which filings or customer disclosures quantify current nuclear backlog or revenue exposure?"
            ),
            Entity(
                id: "company:westinghouse-electric-co-llc",
                canonicalName: "Westinghouse Electric Co. LLC",
                entityType: .company,
                countryCode: "US",
                description: "Named in AP1000/Vogtle public project evidence.",
                nuclearExposureNote: "Project-specific design/vendor context for AP1000 research.",
                evidenceStrength: 90,
                componentCriticality: 85,
                investabilityNote: "Private-company project node useful for mapping investable suppliers and parents around AP1000.",
                openQuestions: "Which public sources connect Westinghouse project roles to specific sub-tier suppliers?"
            ),
            Entity(
                id: "company:bechtel",
                canonicalName: "Bechtel",
                entityType: .company,
                countryCode: "US",
                publicStatus: .private,
                description: "Named in public Vogtle Units 3 and 4 construction evidence.",
                nuclearExposureNote: "Project-specific construction participant evidence; private-company context only.",
                evidenceStrength: 80,
                investabilityNote: "Useful non-public project participant for mapping adjacent public suppliers.",
                openQuestions: "Which subcontractors or public suppliers are named in source-backed Vogtle construction evidence?"
            ),
            Entity(
                id: "company:sizewell-c-ltd",
                canonicalName: "Sizewell C Ltd.",
                entityType: .company,
                countryCode: "GBR",
                description: "Named project company for Sizewell C.",
                nuclearExposureNote: "Project developer context for Sizewell C research.",
                evidenceStrength: 80,
                investabilityNote: "Project-company node helps separate project ownership from reactor design evidence.",
                openQuestions: "Which shareholder and contract disclosures connect Sizewell C Ltd. to investable public companies?"
            ),
            Entity(
                id: "company:edf",
                canonicalName: "EDF",
                entityType: .company,
                countryCode: "FR",
                description: "Named in public Sizewell C project evidence.",
                nuclearExposureNote: "Project participant context for EPR research.",
                evidenceStrength: 80,
                investabilityNote: "Project participant node for mapping EPR exposure context only.",
                openQuestions: "Which public disclosures connect EDF's project role to specific suppliers and contractors?"
            ),
            Entity(
                id: "company:centrica",
                canonicalName: "Centrica",
                entityType: .company,
                countryCode: "GBR",
                description: "Named in public Sizewell C investment evidence.",
                nuclearExposureNote: "Project shareholder context for Sizewell C research.",
                evidenceStrength: 80,
                investabilityNote: "Project participant node for exposure research only; no valuation or recommendation is implied.",
                openQuestions: "Which public filings quantify Sizewell C exposure relative to the broader company?"
            ),
            Entity(
                id: "company:ontario-power-generation",
                canonicalName: "Ontario Power Generation",
                entityType: .company,
                countryCode: "CAN",
                description: "Named in public Darlington SMR project evidence.",
                nuclearExposureNote: "Project-owner/developer context for Darlington SMR research.",
                evidenceStrength: 85,
                investabilityNote: "Project participant node for mapping Canadian SMR supply-chain context.",
                openQuestions: "Which public documents identify supplier packages beyond the starter project evidence?"
            ),
            Entity(
                id: "company:ge-hitachi-nuclear-energy",
                canonicalName: "GE Hitachi Nuclear Energy",
                entityType: .company,
                countryCode: "US",
                description: "Named in public Darlington SMR and NRC vendor-inspection evidence.",
                nuclearExposureNote: "BWRX-300 technology participant and regulator-inspected vendor context.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Private/joint-venture project node useful for tracing adjacent public suppliers.",
                openQuestions: "Which public documents connect GE Hitachi project roles to specific sub-tier suppliers?"
            ),
            Entity(
                id: "company:aecon",
                canonicalName: "AECON",
                entityType: .company,
                countryCode: "CAN",
                description: "Named in public Darlington SMR project evidence and ANS supplier-directory metadata.",
                nuclearExposureNote: "Project construction participant context plus directory-listed capability evidence.",
                evidenceStrength: 80,
                investabilityNote: "Project participant node for exposure research only; no valuation or recommendation is implied.",
                openQuestions: "Which public filings quantify nuclear project exposure relative to the broader company?"
            ),
            Entity(
                id: "company:terrapower-llc",
                canonicalName: "TerraPower, LLC",
                entityType: .company,
                countryCode: "US",
                description: "Named in public Natrium/Kemmerer project evidence plus NRC and ASME source metadata.",
                nuclearExposureNote: "Advanced-reactor developer context for Natrium supply-chain research.",
                evidenceStrength: 85,
                componentCriticality: 85,
                investabilityNote: "Private-company project node useful for tracing adjacent suppliers and quality signals.",
                openQuestions: "Which public documents identify Kemmerer Unit 1 equipment suppliers and safety-related scopes?"
            )
        ]

        let sources = sourceDefinitions.map { source in
            SourceDocument(
                id: source.id,
                title: source.title,
                sourceType: source.sourceType,
                publisher: source.publisher,
                publicationDate: date(source.publicationDateString),
                accessDate: accessDate,
                url: URL(string: source.urlString),
                licenseNote: source.licenseNote,
                trustLevel: source.trustLevel
            )
        }

        let seededRelationships = relationshipDefinitions.map { row in
            Relationship(
                id: row.id,
                subjectEntityID: row.subjectEntityID,
                predicate: row.predicate,
                objectEntityID: row.objectEntityID,
                relationshipScope: scope,
                confidenceScore: row.confidenceScore,
                reviewStatus: .accepted,
                firstSeenDate: date(row.firstSeenDateString),
                lastSeenDate: date(row.lastSeenDateString)
            )
        }

        let evidence = relationshipDefinitions.map { row in
            Evidence(
                id: "evidence:\(row.id)",
                relationshipID: row.id,
                sourceID: row.sourceID,
                evidenceType: row.evidenceType,
                quote: row.evidenceSummary,
                sectionTitle: row.sectionTitle
            )
        }

        return ReactorProjectSeedDataset(
            entities: entities,
            sources: sources,
            relationships: seededRelationships,
            evidence: evidence
        )
    }

    private static func date(_ value: String?) -> Date? {
        value.flatMap(DateParsing.date)
    }
}

private struct ReactorProjectSourceDefinition {
    let id: String
    let title: String
    let sourceType: SourceType
    let publisher: String
    let publicationDateString: String?
    let urlString: String
    let licenseNote: String
    let trustLevel: Int
}

private let sourceDefinitions: [ReactorProjectSourceDefinition] = [
    .init(
        id: "source:doe:vogtle-project",
        title: "DOE Loan Programs Office: Vogtle",
        sourceType: .regulator,
        publisher: "U.S. Department of Energy",
        publicationDateString: nil,
        urlString: "https://www.energy.gov/edf/vogtle",
        licenseNote: "Official U.S. Department of Energy public project page metadata; source document is not bundled.",
        trustLevel: 88
    ),
    .init(
        id: "source:southern-nuclear:plant-vogtle",
        title: "Southern Nuclear: Plant Vogtle",
        sourceType: .companyWebsite,
        publisher: "Southern Nuclear",
        publicationDateString: nil,
        urlString: "https://www.southernnuclear.com/our-plants/plant-vogtle.html",
        licenseNote: "Public company plant page metadata; source document is not bundled.",
        trustLevel: 75
    ),
    .init(
        id: "source:georgia-power:vogtle-unit-3-rpv",
        title: "Georgia Power press release: Vogtle Unit 3 reactor vessel placement",
        sourceType: .pressRelease,
        publisher: "Georgia Power",
        publicationDateString: "2016-11-30",
        urlString: "https://southerncompany.mediaroom.com/2016-11-30-Reactor-vessel-placed-inside-Georgia-Powers-Vogtle-Unit-3",
        licenseNote: "Public press-release metadata; source document is not bundled.",
        trustLevel: 72
    ),
    .init(
        id: "source:georgia-power:vogtle-unit-4-rpv",
        title: "Georgia Power press release: Vogtle Unit 4 reactor vessel placement",
        sourceType: .pressRelease,
        publisher: "Georgia Power",
        publicationDateString: "2018-03-21",
        urlString: "https://www.prnewswire.com/news-releases/306-ton-unit-4-reactor-vessel-placed-at-vogtle-nuclear-expansion-300622029.html",
        licenseNote: "Public press-release metadata; source document is not bundled.",
        trustLevel: 72
    ),
    .init(
        id: "source:bechtel:vogtle-units-3-4",
        title: "Bechtel project page: Vogtle Units 3 and 4",
        sourceType: .companyWebsite,
        publisher: "Bechtel",
        publicationDateString: nil,
        urlString: "https://www.bechtel.com/projects/vogtle-units-3-and-4",
        licenseNote: "Public company project page metadata; source document is not bundled.",
        trustLevel: 70
    ),
    .init(
        id: "source:sizewell-c:project-overview",
        title: "Sizewell C project overview",
        sourceType: .companyWebsite,
        publisher: "Sizewell C",
        publicationDateString: nil,
        urlString: "https://www.sizewellc.com",
        licenseNote: "Public project website metadata; source document is not bundled.",
        trustLevel: 72
    ),
    .init(
        id: "source:sizewell-c:final-investment-decision",
        title: "Sizewell C final investment decision announcement",
        sourceType: .pressRelease,
        publisher: "Sizewell C",
        publicationDateString: "2025-07-22",
        urlString: "https://www.sizewellc.com/news-views/final-investment-decision-reached-for-sizewell-c-the-biggest-british-clean-energy-project-in-a-generation",
        licenseNote: "Public project announcement metadata; source document is not bundled.",
        trustLevel: 72
    ),
    .init(
        id: "source:opg:darlington-smr",
        title: "Ontario Power Generation: Darlington SMR",
        sourceType: .companyWebsite,
        publisher: "Ontario Power Generation",
        publicationDateString: nil,
        urlString: "https://www.opg.com/projects-services/projects/nuclear/smr/darlington-smr",
        licenseNote: "Public utility project page metadata; source document is not bundled.",
        trustLevel: 78
    ),
    .init(
        id: "source:terrapower:kemmerer-construction",
        title: "TerraPower announces construction start for Kemmerer Unit 1",
        sourceType: .pressRelease,
        publisher: "TerraPower",
        publicationDateString: "2024-06-10",
        urlString: "https://www.terrapower.com/TerraPower-Commences-Construction-on-Americas-First-Utility-Scale-Advanced-Nuclear-Power-Plant",
        licenseNote: "Public company announcement metadata; source document is not bundled.",
        trustLevel: 78
    ),
    .init(
        id: "source:bechtel:natrium-project",
        title: "Bechtel project page: Natrium Advanced Reactor Demonstration Project",
        sourceType: .companyWebsite,
        publisher: "Bechtel",
        publicationDateString: nil,
        urlString: "https://www.bechtel.com/projects/natrium-advanced-reactor-demonstration-project",
        licenseNote: "Public company project page metadata; source document is not bundled.",
        trustLevel: 70
    )
]

private struct ReactorProjectRelationshipSeed {
    let id: String
    let subjectEntityID: String
    let predicate: RelationshipPredicate
    let objectEntityID: String
    let sourceID: String
    let evidenceType: EvidenceType
    let confidenceScore: Int
    let firstSeenDateString: String?
    let lastSeenDateString: String?
    let sectionTitle: String
    let evidenceSummary: String
}

private let relationshipDefinitions: [ReactorProjectRelationshipSeed] = [
    .init(id: "rel:reactor-project:vogtle-unit-3:uses-ap1000", subjectEntityID: "reactor_project:vogtle-unit-3", predicate: .usesReactorDesign, objectEntityID: "reactor_design:ap1000", sourceID: "source:doe:vogtle-project", evidenceType: .genericArticle, confidenceScore: 95, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Project technology", evidenceSummary: "DOE project metadata identifies Vogtle Units 3 and 4 as AP1000 nuclear generation projects."),
    .init(id: "rel:reactor-project:vogtle-unit-4:uses-ap1000", subjectEntityID: "reactor_project:vogtle-unit-4", predicate: .usesReactorDesign, objectEntityID: "reactor_design:ap1000", sourceID: "source:doe:vogtle-project", evidenceType: .genericArticle, confidenceScore: 95, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Project technology", evidenceSummary: "DOE project metadata identifies Vogtle Units 3 and 4 as AP1000 nuclear generation projects."),
    .init(id: "rel:reactor-project:southern-nuclear-operates-vogtle-unit-3", subjectEntityID: "subsidiary:southern-nuclear", predicate: .operates, objectEntityID: "reactor_project:vogtle-unit-3", sourceID: "source:southern-nuclear:plant-vogtle", evidenceType: .companyWebsite, confidenceScore: 90, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Plant operator", evidenceSummary: "Southern Nuclear public plant metadata identifies the company as the operator context for Plant Vogtle."),
    .init(id: "rel:reactor-project:southern-nuclear-operates-vogtle-unit-4", subjectEntityID: "subsidiary:southern-nuclear", predicate: .operates, objectEntityID: "reactor_project:vogtle-unit-4", sourceID: "source:southern-nuclear:plant-vogtle", evidenceType: .companyWebsite, confidenceScore: 90, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Plant operator", evidenceSummary: "Southern Nuclear public plant metadata identifies the company as the operator context for Plant Vogtle."),
    .init(id: "rel:reactor-project:georgia-power-vogtle-unit-3", subjectEntityID: "subsidiary:georgia-power", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-3", sourceID: "source:georgia-power:vogtle-unit-3-rpv", evidenceType: .pressRelease, confidenceScore: 90, firstSeenDateString: "2016-11-30", lastSeenDateString: "2016-11-30", sectionTitle: "Project owner context", evidenceSummary: "Georgia Power press-release metadata identifies Plant Vogtle Unit 3 ownership and project context."),
    .init(id: "rel:reactor-project:georgia-power-vogtle-unit-4", subjectEntityID: "subsidiary:georgia-power", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-4", sourceID: "source:georgia-power:vogtle-unit-4-rpv", evidenceType: .pressRelease, confidenceScore: 90, firstSeenDateString: "2018-03-21", lastSeenDateString: "2018-03-21", sectionTitle: "Project owner context", evidenceSummary: "Georgia Power press-release metadata identifies Plant Vogtle Unit 4 ownership and project context."),
    .init(id: "rel:reactor-project:doosan-vogtle-unit-3", subjectEntityID: "company:doosan-enerbility", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-3", sourceID: "source:georgia-power:vogtle-unit-3-rpv", evidenceType: .pressRelease, confidenceScore: 90, firstSeenDateString: "2016-11-30", lastSeenDateString: "2016-11-30", sectionTitle: "Reactor vessel fabrication", evidenceSummary: "Georgia Power press-release metadata says the Vogtle Unit 3 reactor vessel was fabricated by Doosan in South Korea."),
    .init(id: "rel:reactor-project:doosan-vogtle-unit-4", subjectEntityID: "company:doosan-enerbility", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-4", sourceID: "source:georgia-power:vogtle-unit-4-rpv", evidenceType: .pressRelease, confidenceScore: 90, firstSeenDateString: "2018-03-21", lastSeenDateString: "2018-03-21", sectionTitle: "Reactor vessel fabrication", evidenceSummary: "Georgia Power press-release metadata says the Vogtle Unit 4 reactor vessel was fabricated by Doosan in South Korea."),
    .init(id: "rel:reactor-project:bechtel-vogtle-unit-3", subjectEntityID: "company:bechtel", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-3", sourceID: "source:bechtel:vogtle-units-3-4", evidenceType: .companyWebsite, confidenceScore: 88, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Construction project", evidenceSummary: "Bechtel public project metadata identifies the company with Vogtle Units 3 and 4 construction work."),
    .init(id: "rel:reactor-project:bechtel-vogtle-unit-4", subjectEntityID: "company:bechtel", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-4", sourceID: "source:bechtel:vogtle-units-3-4", evidenceType: .companyWebsite, confidenceScore: 88, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Construction project", evidenceSummary: "Bechtel public project metadata identifies the company with Vogtle Units 3 and 4 construction work."),
    .init(id: "rel:reactor-project:westinghouse-vogtle-unit-3", subjectEntityID: "company:westinghouse-electric-co-llc", predicate: .participatesInProject, objectEntityID: "reactor_project:vogtle-unit-3", sourceID: "source:georgia-power:vogtle-unit-3-rpv", evidenceType: .pressRelease, confidenceScore: 88, firstSeenDateString: "2016-11-30", lastSeenDateString: "2016-11-30", sectionTitle: "Project construction context", evidenceSummary: "Georgia Power press-release metadata names Westinghouse in the Vogtle Unit 3 project construction context."),
    .init(id: "rel:reactor-project:westinghouse-ap1000", subjectEntityID: "company:westinghouse-electric-co-llc", predicate: .participatesInProject, objectEntityID: "reactor_design:ap1000", sourceID: "source:doe:vogtle-project", evidenceType: .genericArticle, confidenceScore: 88, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "AP1000 design context", evidenceSummary: "DOE project metadata identifies Vogtle Units 3 and 4 as AP1000 projects, providing source-backed AP1000 design context for Westinghouse research."),
    .init(id: "rel:reactor-project:southern-company-owns-georgia-power", subjectEntityID: "company:southern-company", predicate: .owns, objectEntityID: "subsidiary:georgia-power", sourceID: "source:georgia-power:vogtle-unit-4-rpv", evidenceType: .pressRelease, confidenceScore: 85, firstSeenDateString: "2018-03-21", lastSeenDateString: "2018-03-21", sectionTitle: "Parent company context", evidenceSummary: "Georgia Power press-release metadata identifies Georgia Power as a Southern Company subsidiary."),
    .init(id: "rel:reactor-project:southern-company-owns-southern-nuclear", subjectEntityID: "company:southern-company", predicate: .owns, objectEntityID: "subsidiary:southern-nuclear", sourceID: "source:southern-nuclear:plant-vogtle", evidenceType: .companyWebsite, confidenceScore: 85, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Parent company context", evidenceSummary: "Southern Nuclear public plant metadata provides Southern Nuclear project/operator context within the Southern Company plant ecosystem."),
    .init(id: "rel:reactor-project:sizewell-c:uses-epr", subjectEntityID: "reactor_project:sizewell-c", predicate: .usesReactorDesign, objectEntityID: "reactor_design:epr", sourceID: "source:sizewell-c:project-overview", evidenceType: .companyWebsite, confidenceScore: 90, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Project technology", evidenceSummary: "Sizewell C public project metadata identifies the project as using two EPR units."),
    .init(id: "rel:reactor-project:sizewell-c-ltd-sizewell-c", subjectEntityID: "company:sizewell-c-ltd", predicate: .participatesInProject, objectEntityID: "reactor_project:sizewell-c", sourceID: "source:sizewell-c:project-overview", evidenceType: .companyWebsite, confidenceScore: 88, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Project company", evidenceSummary: "Sizewell C public project metadata identifies Sizewell C Ltd. with the Sizewell C project."),
    .init(id: "rel:reactor-project:edf-sizewell-c", subjectEntityID: "company:edf", predicate: .participatesInProject, objectEntityID: "reactor_project:sizewell-c", sourceID: "source:sizewell-c:final-investment-decision", evidenceType: .pressRelease, confidenceScore: 88, firstSeenDateString: "2025-07-22", lastSeenDateString: "2025-07-22", sectionTitle: "Project shareholders", evidenceSummary: "Sizewell C final-investment-decision metadata names EDF among project shareholders."),
    .init(id: "rel:reactor-project:centrica-sizewell-c", subjectEntityID: "company:centrica", predicate: .participatesInProject, objectEntityID: "reactor_project:sizewell-c", sourceID: "source:sizewell-c:final-investment-decision", evidenceType: .pressRelease, confidenceScore: 88, firstSeenDateString: "2025-07-22", lastSeenDateString: "2025-07-22", sectionTitle: "Project shareholders", evidenceSummary: "Sizewell C final-investment-decision metadata names Centrica among project shareholders."),
    .init(id: "rel:reactor-project:darlington-smr:uses-bwrx-300", subjectEntityID: "reactor_project:darlington-smr", predicate: .usesReactorDesign, objectEntityID: "reactor_design:bwrx-300", sourceID: "source:opg:darlington-smr", evidenceType: .companyWebsite, confidenceScore: 95, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Project technology", evidenceSummary: "Ontario Power Generation public project metadata identifies Darlington SMR as a BWRX-300 project."),
    .init(id: "rel:reactor-project:opg-darlington-smr", subjectEntityID: "company:ontario-power-generation", predicate: .participatesInProject, objectEntityID: "reactor_project:darlington-smr", sourceID: "source:opg:darlington-smr", evidenceType: .companyWebsite, confidenceScore: 90, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Project owner context", evidenceSummary: "Ontario Power Generation public project metadata identifies OPG with the Darlington SMR project."),
    .init(id: "rel:reactor-project:ge-hitachi-darlington-smr", subjectEntityID: "company:ge-hitachi-nuclear-energy", predicate: .participatesInProject, objectEntityID: "reactor_project:darlington-smr", sourceID: "source:opg:darlington-smr", evidenceType: .companyWebsite, confidenceScore: 90, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Technology participant", evidenceSummary: "Ontario Power Generation public project metadata identifies GE Hitachi Nuclear Energy with the Darlington SMR technology context."),
    .init(id: "rel:reactor-project:aecon-darlington-smr", subjectEntityID: "company:aecon", predicate: .participatesInProject, objectEntityID: "reactor_project:darlington-smr", sourceID: "source:opg:darlington-smr", evidenceType: .companyWebsite, confidenceScore: 88, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "Construction participant", evidenceSummary: "Ontario Power Generation public project metadata identifies Aecon with the Darlington SMR project context."),
    .init(id: "rel:reactor-project:kemmerer-unit-1:uses-natrium", subjectEntityID: "reactor_project:kemmerer-unit-1", predicate: .usesReactorDesign, objectEntityID: "reactor_design:natrium", sourceID: "source:terrapower:kemmerer-construction", evidenceType: .pressRelease, confidenceScore: 95, firstSeenDateString: "2024-06-10", lastSeenDateString: "2024-06-10", sectionTitle: "Project technology", evidenceSummary: "TerraPower public announcement metadata identifies Kemmerer Unit 1 as a Natrium project."),
    .init(id: "rel:reactor-project:terrapower-kemmerer-unit-1", subjectEntityID: "company:terrapower-llc", predicate: .participatesInProject, objectEntityID: "reactor_project:kemmerer-unit-1", sourceID: "source:terrapower:kemmerer-construction", evidenceType: .pressRelease, confidenceScore: 95, firstSeenDateString: "2024-06-10", lastSeenDateString: "2024-06-10", sectionTitle: "Project developer", evidenceSummary: "TerraPower public announcement metadata identifies the company with the Kemmerer Unit 1 Natrium project."),
    .init(id: "rel:reactor-project:bechtel-kemmerer-unit-1", subjectEntityID: "company:bechtel", predicate: .participatesInProject, objectEntityID: "reactor_project:kemmerer-unit-1", sourceID: "source:bechtel:natrium-project", evidenceType: .companyWebsite, confidenceScore: 88, firstSeenDateString: nil, lastSeenDateString: nil, sectionTitle: "EPC participant", evidenceSummary: "Bechtel public project metadata identifies the company with the Natrium Advanced Reactor Demonstration Project.")
]
