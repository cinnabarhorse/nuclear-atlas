import CoreModels
import Foundation
import Utilities

struct NRCVendorInspectionSeedDataset {
    static let scope = "nrc_vendor_inspection"
    static let minimumRelationshipCount = inspections.count

    var entities: [Entity]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> NRCVendorInspectionSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()

        let entities = uniqueEntities(from: inspections)
        let sources = inspections.map { inspection in
            SourceDocument(
                id: inspection.sourceID,
                title: "NRC vendor QA inspection report: \(inspection.reportName) (\(inspection.reportDateString))",
                sourceType: .regulator,
                publisher: "U.S. Nuclear Regulatory Commission",
                publicationDate: DateParsing.date(inspection.reportDateString),
                accessDate: accessDate,
                url: URL(string: inspection.reportURLString),
                accessionNumber: inspection.accessionNumber,
                licenseNote: "Official NRC public vendor inspection report metadata; report PDFs are not bundled.",
                trustLevel: 90
            )
        }

        let relationships = inspections.map { inspection in
            Relationship(
                id: inspection.relationshipID,
                subjectEntityID: inspection.entityID,
                predicate: .inspectedBy,
                objectText: "U.S. Nuclear Regulatory Commission",
                relationshipScope: scope,
                confidenceScore: 72,
                reviewStatus: .accepted,
                firstSeenDate: DateParsing.date(inspection.reportDateString),
                lastSeenDate: DateParsing.date(inspection.reportDateString)
            )
        }

        let evidence = inspections.map { inspection in
            Evidence(
                id: "evidence:\(inspection.relationshipID)",
                relationshipID: inspection.relationshipID,
                sourceID: inspection.sourceID,
                evidenceType: .regulatoryInspection,
                quote: "NRC vendor inspection metadata identifies \(inspection.reportName) and scope: \(inspection.scopeSummary).",
                sectionTitle: "Vendor Quality Assurance inspection report"
            )
        }

        return NRCVendorInspectionSeedDataset(
            entities: entities,
            sources: sources,
            relationships: relationships,
            evidence: evidence
        )
    }

    private static func uniqueEntities(from inspections: [NRCVendorInspection]) -> [Entity] {
        var seen: Set<String> = []
        var entities: [Entity] = []
        for inspection in inspections where seen.insert(inspection.entityID).inserted {
            entities.append(Entity(
                id: inspection.entityID,
                canonicalName: inspection.canonicalName,
                entityType: inspection.entityType,
                countryCode: inspection.countryCode,
                publicStatus: inspection.publicStatus,
                description: "Named in an NRC vendor quality assurance inspection report.",
                nuclearExposureNote: "NRC vendor inspection evidence only; this does not prove a supply contract or current revenue exposure.",
                evidenceStrength: 90,
                investabilityNote: "Regulator-backed supply-chain research signal, not an investment recommendation.",
                openQuestions: "What customer, certification, or filing evidence connects this inspection scope to investable exposure?"
            ))
        }
        return entities
    }
}

private struct NRCVendorInspection {
    let entityID: String
    let canonicalName: String
    let entityType: EntityType
    let countryCode: String?
    let publicStatus: PublicStatus
    let reportName: String
    let reportDateString: String
    let accessionNumber: String
    let reportURLString: String
    let scopeSummary: String

    var sourceID: String {
        "source:nrc:vendor-inspection:\(accessionNumber.lowercased())"
    }

    var relationshipID: String {
        "rel:nrc-vendor-inspection:\(accessionNumber.lowercased())"
    }

    init(
        entityID: String,
        canonicalName: String,
        entityType: EntityType = .company,
        countryCode: String? = "US",
        publicStatus: PublicStatus = .unknown,
        reportName: String,
        reportDateString: String,
        accessionNumber: String,
        reportURLString: String,
        scopeSummary: String
    ) {
        self.entityID = entityID
        self.canonicalName = canonicalName
        self.entityType = entityType
        self.countryCode = countryCode
        self.publicStatus = publicStatus
        self.reportName = reportName
        self.reportDateString = reportDateString
        self.accessionNumber = accessionNumber
        self.reportURLString = reportURLString
        self.scopeSummary = scopeSummary
    }
}

private let inspections: [NRCVendorInspection] = [
    .init(entityID: "company:terrapower-llc", canonicalName: "TerraPower, LLC", reportName: "TerraPower, LLC", reportDateString: "2026-04-22", accessionNumber: "ML26106A226", reportURLString: "https://www.nrc.gov/docs/ML2610/ML26106A226.pdf", scopeSummary: "QA and Part 21 review for Natrium Reactor Plant design and testing activities"),
    .init(entityID: "company:celeros-flow-america", canonicalName: "Celeros Flow America", reportName: "Flow America", reportDateString: "2026-02-12", accessionNumber: "ML26036A313", reportURLString: "https://www.nrc.gov/docs/ML2603/ML26036A313.pdf", scopeSummary: "safety-related pumps, valves, parts, and appurtenances for NRC-regulated facilities"),
    .init(entityID: "company:westinghouse-electric-co-llc", canonicalName: "Westinghouse Electric Co. LLC", reportName: "Westinghouse Electric Company", reportDateString: "2026-01-13", accessionNumber: "ML25352A091", reportURLString: "https://www.nrc.gov/docs/ML2535/ML25352A091.pdf", scopeSummary: "Limerick Generating Station digital plant protection system supply activities"),
    .init(entityID: "company:operation-technology-incorporated", canonicalName: "Operation Technology, Incorporated", reportName: "Operation Technology, Incorporated", reportDateString: "2025-11-21", accessionNumber: "ML25321A063", reportURLString: "https://www.nrc.gov/docs/ML2532/ML25321A063.pdf", scopeSummary: "electrical power system analysis and operation software for NRC-regulated facilities"),
    .init(entityID: "company:element-materials-technology", canonicalName: "Element Materials Technology", reportName: "Element Materials Technology", reportDateString: "2025-09-30", accessionNumber: "ML25262A059", reportURLString: "https://www.nrc.gov/docs/ML2526/ML25262A059.pdf", scopeSummary: "safety-related testing activities for NRC-regulated facilities"),
    .init(entityID: "company:sargent-lundy", canonicalName: "Sargent & Lundy", reportName: "Sargent & Lundy, LLC", reportDateString: "2025-08-26", accessionNumber: "ML25223A330", reportURLString: "https://www.nrc.gov/docs/ML2522/ML25223A330.pdf", scopeSummary: "safety-related services for NRC-regulated facilities"),
    .init(entityID: "company:ge-hitachi-nuclear-energy", canonicalName: "GE Hitachi Nuclear Energy", reportName: "GE Hitachi Nuclear Energy", reportDateString: "2025-07-24", accessionNumber: "ML25189A437", reportURLString: "https://www.nrc.gov/docs/ML2518/ML25189A437.pdf", scopeSummary: "safety-related and balance-of-plant equipment and services"),
    .init(entityID: "company:mistras-services", canonicalName: "Mistras Services", reportName: "Mistras Services", reportDateString: "2025-06-30", accessionNumber: "ML25175A336", reportURLString: "https://www.nrc.gov/docs/ML2517/ML25175A336.pdf", scopeSummary: "nondestructive examinations of safety-related structures, systems, and components"),
    .init(entityID: "company:flowserve-corporation-pump-division", canonicalName: "Flowserve Corporation Pump Division", reportName: "Flowserve Corporation Pump Division", reportDateString: "2025-05-23", accessionNumber: "ML25125A120", reportURLString: "https://www.nrc.gov/docs/ML2512/ML25125A120.pdf", scopeSummary: "ASME and non-ASME safety-related pumps and replacement parts"),
    .init(entityID: "company:southwest-research-institute", canonicalName: "Southwest Research Institute", reportName: "Southwest Research Institute", reportDateString: "2025-04-07", accessionNumber: "ML25085A405", reportURLString: "https://www.nrc.gov/docs/ML2508/ML25085A405.pdf", scopeSummary: "testing and analysis services for safety-related components"),
    .init(entityID: "company:analysis-and-measurement-services-corp-ams", canonicalName: "Analysis and Measurement Services Corp. (AMS)", reportName: "Analysis & Measurement Services Corporation", reportDateString: "2025-03-14", accessionNumber: "ML25071A181", reportURLString: "https://www.nrc.gov/docs/ML2507/ML25071A181.pdf", scopeSummary: "radiation monitoring equipment and in-core radiation detectors and instrumentation"),
    .init(entityID: "company:framatome-inc", canonicalName: "Framatome Inc.", reportName: "Framatome Inc.", reportDateString: "2025-02-14", accessionNumber: "ML25034A271", reportURLString: "https://www.nrc.gov/docs/ML2503/ML25034A271.pdf", scopeSummary: "safeguards information protection program related to new reactor designs"),
    .init(entityID: "company:sulzer-pumps-us-inc", canonicalName: "Sulzer Pumps (US) Inc.", reportName: "Sulzer Pumps (US) Inc.", reportDateString: "2024-12-31", accessionNumber: "ML24366A100", reportURLString: "https://www.nrc.gov/docs/ML2436/ML24366A100.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "company:conval-inc", canonicalName: "Conval, Inc.", reportName: "Conval Inc.", reportDateString: "2024-12-09", accessionNumber: "ML24324A221", reportURLString: "https://www.nrc.gov/docs/ML2432/ML24324A221.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "facility:framatome-fuel-fabrication-richland", canonicalName: "Framatome Fuel Fabrication - Richland", entityType: .facility, reportName: "Framatome Fuel Fabrication", reportDateString: "2024-11-08", accessionNumber: "ML24302A313", reportURLString: "https://www.nrc.gov/docs/ML2430/ML24302A313.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "company:analysis-and-measurement-services-corp-ams", canonicalName: "Analysis and Measurement Services Corp. (AMS)", reportName: "Analysis & Measurement Services Corporation", reportDateString: "2024-10-08", accessionNumber: "ML24270A144", reportURLString: "https://www.nrc.gov/docs/ML2427/ML24270A144.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "company:energy-steel", canonicalName: "Energy Steel", reportName: "Energy Steel and Supply Company", reportDateString: "2024-08-26", accessionNumber: "ML24219A257", reportURLString: "https://www.nrc.gov/docs/ML2421/ML24219A257.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "company:paragon-energy-solutions", canonicalName: "Paragon Energy Solutions", reportName: "Paragon Energy Solutions, LLC", reportDateString: "2024-07-31", accessionNumber: "ML24222A673", reportURLString: "https://www.nrc.gov/docs/ML2422/ML24222A673.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "company:doosan-enerbility", canonicalName: "Doosan Enerbility", countryCode: "KR", reportName: "Doosan Enerbility", reportDateString: "2024-07-08", accessionNumber: "ML24177A154", reportURLString: "https://www.nrc.gov/docs/ML2417/ML24177A154.pdf", scopeSummary: "selected QA and Part 21 activities for NRC-regulated facilities"),
    .init(entityID: "company:westinghouse-electric-co-llc", canonicalName: "Westinghouse Electric Co. LLC", reportName: "Westinghouse Electric Company", reportDateString: "2024-06-18", accessionNumber: "ML24169A203", reportURLString: "https://www.nrc.gov/docs/ML2416/ML24169A203.pdf", scopeSummary: "design and engineering services for safety-related structures, systems, and components"),
    .init(entityID: "company:westinghouse-electric-co-llc", canonicalName: "Westinghouse Electric Co. LLC", reportName: "Westinghouse Electric Company - Hopkins", reportDateString: "2024-04-01", accessionNumber: "ML24087A179", reportURLString: "https://www.nrc.gov/docs/ML2408/ML24087A179.pdf", scopeSummary: "selected QA and Part 21 activities at the Hopkins facility"),
    .init(entityID: "company:thermo-fisher-scientific", canonicalName: "Thermo Fisher Scientific", publicStatus: .public, reportName: "Thermo Fisher Scientific", reportDateString: "2023-12-03", accessionNumber: "ML23331A790", reportURLString: "https://www.nrc.gov/docs/ML2333/ML23331A790.pdf", scopeSummary: "replacement parts manufacturing plus calibration and repair services"),
    .init(entityID: "company:curtiss-wright", canonicalName: "Curtiss-Wright", publicStatus: .public, reportName: "Curtiss-Wright, QualTech NP", reportDateString: "2023-04-03", accessionNumber: "ML23076A108", reportURLString: "https://www.nrc.gov/docs/ML2307/ML23076A108.pdf", scopeSummary: "commercial-grade dedication, seismic qualification, and containment products"),
    .init(entityID: "company:curtiss-wright", canonicalName: "Curtiss-Wright", publicStatus: .public, reportName: "Curtiss-Wright - EMS - Target Rock", reportDateString: "2023-03-08", accessionNumber: "ML23062A501", reportURLString: "https://www.nrc.gov/docs/ML2306/ML23062A501.pdf", scopeSummary: "qualification, fabrication, manufacturing, and testing of safety-related valves and components"),
    .init(entityID: "company:valcor-engineering-corp", canonicalName: "Valcor Engineering Corp.", reportName: "Valcor Engineering Corporation", reportDateString: "2023-06-21", accessionNumber: "ML23166A368", reportURLString: "https://www.nrc.gov/docs/ML2316/ML23166A368.pdf", scopeSummary: "manufacturing of valves for NRC-regulated facilities")
]
