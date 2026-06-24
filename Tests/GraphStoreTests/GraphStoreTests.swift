import CoreModels
import Foundation
import GraphEngine
@testable import GraphStore
import ImportPipeline
import XCTest

final class GraphStoreTests: XCTestCase {
    func testMigrationsSeedDemoAndSearch() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let entities = try database.entities()
        XCTAssertGreaterThanOrEqual(entities.filter { $0.entityType == .company }.count, PublicSeedDataset.minimumCompanyEntityCount)
        XCTAssertGreaterThanOrEqual(try database.components().count, PublicSeedDataset.categoryCount)
        XCTAssertNotNil(try database.entity(id: "company:westinghouse-electric-co-llc"))
        XCTAssertNotNil(try database.entity(id: "company:framatome-inc"))
        XCTAssertNotNil(try database.entity(id: "company:mirion-technologies-inc"))
        XCTAssertNotNil(try database.entity(id: "company:bwx-technologies-inc"))
        XCTAssertNotNil(try database.entity(id: "company:centrus-energy-corp"))

        let publicSeedRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: ["public_seed"]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(publicSeedRelationships, PublicSeedDataset.minimumRelationshipCount)
        let publicMarketRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [PublicMarketSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(publicMarketRelationships, PublicMarketSeedDataset.minimumRelationshipCount)
        let nrcVendorInspectionRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [NRCVendorInspectionSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(nrcVendorInspectionRelationships, NRCVendorInspectionSeedDataset.minimumRelationshipCount)
        let asmeNuclearCertificateRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [ASMENuclearCertificateSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(asmeNuclearCertificateRelationships, ASMENuclearCertificateSeedDataset.minimumRelationshipCount)
        let asmeNQA1CertificationRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [ASMENQA1CertificationSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(asmeNQA1CertificationRelationships, ASMENQA1CertificationSeedDataset.minimumRelationshipCount)
        let reactorProjectRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [ReactorProjectSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(reactorProjectRelationships, ReactorProjectSeedDataset.minimumRelationshipCount)
        let neiComponentMapRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [NEIComponentMapSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(neiComponentMapRelationships, NEIComponentMapSeedDataset.minimumRelationshipCount)
        let iaeaPRISRelationships = try database.dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [IAEAPRISSeedDataset.scope]
            ) ?? 0
        }
        XCTAssertGreaterThanOrEqual(iaeaPRISRelationships, IAEAPRISSeedDataset.minimumRelationshipCount)
        let coverage = try database.coverageStats()
        XCTAssertGreaterThanOrEqual(coverage.companyCount, PublicSeedDataset.minimumCompanyEntityCount)
        XCTAssertGreaterThanOrEqual(coverage.publicCompanyCount, PublicMarketSeedDataset.listingCount + 15)
        XCTAssertGreaterThanOrEqual(coverage.marketLinkedCompanyCount, 245)
        XCTAssertGreaterThanOrEqual(coverage.evidenceCount, PublicSeedDataset.minimumRelationshipCount)
        XCTAssertGreaterThanOrEqual(coverage.sourceCount, PublicSeedDataset.directoryProfileCount)
        XCTAssertEqual(coverage.companyCount, 979)
        XCTAssertEqual(coverage.marketLinkedCompanyCount, 249)
        XCTAssertEqual(coverage.componentCount, 2_492)
        XCTAssertEqual(coverage.relationshipCount, 30_363)
        XCTAssertEqual(coverage.evidenceCount, 30_362)
        XCTAssertEqual(coverage.sourceCount, 1_084)
        let bwxt = try XCTUnwrap(try database.entity(id: "company:bwx-technologies-inc"))
        XCTAssertEqual(bwxt.publicStatus, .public)
        XCTAssertEqual(bwxt.ticker, "BWXT")
        XCTAssertEqual(bwxt.exchange, "NYSE")
        let aecon = try XCTUnwrap(try database.entity(id: "company:aecon"))
        XCTAssertEqual(aecon.publicStatus, .public)
        XCTAssertEqual(aecon.ticker, "AEGXF")
        let deepFission = try XCTUnwrap(try database.entity(id: "company:deep-fission"))
        XCTAssertEqual(deepFission.publicStatus, .public)
        XCTAssertEqual(deepFission.ticker, "FISN")
        let ihi = try XCTUnwrap(try database.entity(id: "company:ihi-corporation"))
        XCTAssertEqual(ihi.publicStatus, .public)
        XCTAssertEqual(ihi.ticker, "IHICF")
        let aspIsotopes = try XCTUnwrap(try database.entity(id: "company:asp-isotopes-inc"))
        XCTAssertEqual(aspIsotopes.publicStatus, .public)
        XCTAssertEqual(aspIsotopes.ticker, "ASPI")
        let koreaElectric = try XCTUnwrap(try database.entity(id: "company:korea-electric-power-corp"))
        XCTAssertEqual(koreaElectric.publicStatus, .public)
        XCTAssertEqual(koreaElectric.ticker, "KEP")
        let geVernova = try XCTUnwrap(try database.entity(id: "company:ge-vernova-inc"))
        XCTAssertEqual(geVernova.publicStatus, .public)
        XCTAssertEqual(geVernova.ticker, "GEV")
        let emerson = try XCTUnwrap(try database.entity(id: "company:emerson-electric-co"))
        XCTAssertEqual(emerson.publicStatus, .public)
        XCTAssertEqual(emerson.ticker, "EMR")
        let l3harris = try XCTUnwrap(try database.entity(id: "company:l3harris-technologies-inc"))
        XCTAssertEqual(l3harris.publicStatus, .public)
        XCTAssertEqual(l3harris.ticker, "LHX")
        let xEnergy = try XCTUnwrap(try database.entity(id: "company:x-energy-inc"))
        XCTAssertEqual(xEnergy.publicStatus, .public)
        XCTAssertEqual(xEnergy.ticker, "XE")
        let generalDynamics = try XCTUnwrap(try database.entity(id: "company:general-dynamics-corp"))
        XCTAssertEqual(generalDynamics.publicStatus, .public)
        XCTAssertEqual(generalDynamics.ticker, "GD")
        let brookfield = try XCTUnwrap(try database.entity(id: "company:brookfield-corp"))
        XCTAssertEqual(brookfield.publicStatus, .public)
        XCTAssertEqual(brookfield.ticker, "BN")
        XCTAssertNotNil(try database.entity(id: "company:nuscale-power-corp"))
        XCTAssertNotNil(try database.entity(id: "security:bwxt-listed-security"))
        XCTAssertNotNil(try database.entity(id: "security:so-listed-security"))
        XCTAssertNotNil(try database.entity(id: "security:gev-listed-security"))
        XCTAssertNotNil(try database.entity(id: "security:lhx-listed-security"))
        XCTAssertNotNil(try database.entity(id: "security:bn-listed-security"))
        XCTAssertNotNil(try database.entity(id: "company:doosan-enerbility"))
        XCTAssertNotNil(try database.entity(id: "reactor_project:vogtle-unit-3"))
        XCTAssertNotNil(try database.entity(id: "reactor_project:vogtle-unit-4"))
        XCTAssertNotNil(try database.entity(id: "reactor_project:sizewell-c"))
        XCTAssertNotNil(try database.entity(id: "reactor_project:darlington-smr"))
        XCTAssertNotNil(try database.entity(id: "reactor_project:kemmerer-unit-1"))
        XCTAssertNotNil(try database.entity(id: "reactor_design:ap1000"))
        XCTAssertNotNil(try database.entity(id: "reactor_design:epr"))
        XCTAssertNotNil(try database.entity(id: "reactor_design:bwrx-300"))
        XCTAssertNotNil(try database.entity(id: "reactor_design:natrium"))
        XCTAssertNotNil(try database.entity(id: NEIComponentMapSeedDataset.sourceEntityID))
        XCTAssertNotNil(try database.entity(id: IAEAPRISSeedDataset.sourceEntityID))
        XCTAssertNotNil(try database.entity(id: ASMENQA1CertificationSeedDataset.sourceEntityID))
        XCTAssertTrue(try database.certifications().contains { $0.id == ASMENQA1CertificationSeedDataset.certificationID })
        XCTAssertTrue(try database.components().contains { $0.id == "component:nei-reactor-coolant-pump" })
        XCTAssertTrue(try database.components().contains { $0.id == "component:nei-large-forgings" })

        let graph = try database.loadGraph()
        XCTAssertGreaterThan(graph.nodes.count, 0)
        XCTAssertGreaterThan(graph.edges.count, 0)
        XCTAssertLessThanOrEqual(graph.edges.count, 450)
        XCTAssertGreaterThan(graph.stats.hiddenCount, 20_000)
        let expandedGraph = try database.loadGraph(filters: GraphFilters(minimumConfidence: 0, includeInferred: true, edgeLimit: .twentyFiveThousand))
        XCTAssertEqual(expandedGraph.edges.count, 25_000)
        XCTAssertGreaterThan(expandedGraph.nodes.count, graph.nodes.count)
        XCTAssertGreaterThan(expandedGraph.stats.hiddenCount, 0)
        let bottlenecks = try database.componentBottleneckSummaries(limit: 40)
        XCTAssertFalse(bottlenecks.isEmpty)
        XCTAssertEqual(bottlenecks.map(\.bottleneckScore), bottlenecks.map(\.bottleneckScore).sorted(by: >))
        XCTAssertTrue(bottlenecks.allSatisfy { $0.supplierCount > 0 && $0.relationshipCount > 0 && $0.evidenceCount > 0 })
        let publicExposure = try XCTUnwrap(bottlenecks.first { $0.publicCompanyCount > 0 })
        XCTAssertFalse(publicExposure.topPublicCompanies.isEmpty)
        XCTAssertTrue(publicExposure.signals.contains { $0.contains("public exposure") })
        let countryExposures = try database.countryExposureSummaries(limit: 12)
        XCTAssertFalse(countryExposures.isEmpty)
        XCTAssertEqual(countryExposures.map(\.exposureScore), countryExposures.map(\.exposureScore).sorted(by: >))
        XCTAssertTrue(countryExposures.allSatisfy { $0.supplierCount > 0 && $0.componentCount > 0 && $0.evidenceCount > 0 })
        let regionalPublicExposure = try XCTUnwrap(countryExposures.first { $0.publicExposureCount > 0 })
        XCTAssertFalse(regionalPublicExposure.topComponents.isEmpty)
        XCTAssertTrue(regionalPublicExposure.signals.contains { $0.contains("public exposure") })
        let demoGraph = try database.loadGraph(filters: GraphFilters(searchQuery: "Atlas Forge"))
        let citedEdge = try XCTUnwrap(demoGraph.edges.first { $0.id == "rel:demo:atlas-forge-large-forgings" })
        XCTAssertTrue(citedEdge.sourceTitles.contains("Synthetic demo data - not a public supplier claim"))

        let search = try database.searchEntities("Atlas Forge")
        XCTAssertEqual(search.first?.canonicalName, "Atlas Forge Works")
        let tickerSearch = try database.searchEntities("BWXT")
        XCTAssertEqual(tickerSearch.first?.id, "company:bwx-technologies-inc")
        let tickerCatalogSearch = try database.searchCatalog("BWXT")
        XCTAssertEqual(tickerCatalogSearch.first?.entityID, "company:bwx-technologies-inc")
        let supplierSearch = try database.searchEntities("Westinghouse Electric Co. LLC")
        XCTAssertTrue(supplierSearch.contains { $0.id == "company:westinghouse-electric-co-llc" })
        let supplierGraph = try database.loadGraph(filters: GraphFilters(searchQuery: "Westinghouse Electric Co. LLC"))
        XCTAssertGreaterThan(supplierGraph.edges.count, 100)
        XCTAssertTrue(supplierGraph.edges.contains { $0.sourceID == "company:westinghouse-electric-co-llc" })
        XCTAssertTrue(supplierGraph.edges.contains { $0.predicate == .inspectedBy })
        let asmeSearch = try database.searchCatalog("N-1149")
        XCTAssertTrue(asmeSearch.contains { $0.relationshipID == "rel:asme-cert:n-1149:n" })
        let certificationSearch = try database.searchCatalog("ASME NPT")
        XCTAssertTrue(certificationSearch.contains { $0.certificationID == "certification:asme-npt" })
        let projectSearch = try database.searchCatalog("AP1000")
        XCTAssertTrue(projectSearch.contains { $0.entityID == "reactor_design:ap1000" })
        let vogtleSearch = try database.searchCatalog("Vogtle Unit 3")
        XCTAssertTrue(vogtleSearch.contains { $0.entityID == "reactor_project:vogtle-unit-3" })
        let bwrxSearch = try database.searchCatalog("BWRX-300")
        XCTAssertTrue(bwrxSearch.contains { $0.entityID == "reactor_design:bwrx-300" })
        let darlingtonSearch = try database.searchCatalog("Darlington SMR")
        XCTAssertTrue(darlingtonSearch.contains { $0.entityID == "reactor_project:darlington-smr" })
        let natriumSearch = try database.searchCatalog("Natrium")
        XCTAssertTrue(natriumSearch.contains { $0.entityID == "reactor_design:natrium" })
        let nrcSearch = try database.searchCatalog("ML23331A790")
        XCTAssertTrue(nrcSearch.contains { $0.relationshipID == "rel:nrc-vendor-inspection:ml23331a790" })
        let neiSearch = try database.searchCatalog("NEI Supply Chain Map")
        XCTAssertTrue(neiSearch.contains { $0.category == .source && $0.relationshipID?.hasPrefix("rel:nei-component-map:") == true })
        let neiComponentSearch = try database.searchCatalog("Reactor Coolant Pump")
        XCTAssertTrue(neiComponentSearch.contains { $0.componentID == "component:nei-reactor-coolant-pump" })
        let prisSearch = try database.searchCatalog("IAEA PRIS")
        XCTAssertTrue(prisSearch.contains { $0.category == .source && $0.relationshipID?.hasPrefix("rel:iaea-pris:") == true })
        let nqa1SourceSearch = try database.searchCatalog("Nuclear Quality Assurance")
        XCTAssertTrue(nqa1SourceSearch.contains { $0.category == .source && $0.relationshipID == "rel:asme-nqa1:certification-program" })
        let nqa1CertificationSearch = try database.searchCatalog("Quality Program Certificate")
        XCTAssertTrue(nqa1CertificationSearch.contains { $0.certificationID == ASMENQA1CertificationSeedDataset.certificationID })
        XCTAssertTrue(try database.validateEvidenceCoverage().isEmpty)
    }

    func testPublicSeedCSVDocumentsANSStarterCompanies() throws {
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let companiesURL = packageRoot.appendingPathComponent("data/public/ans_buyers_guide_companies.csv")
        let categoriesURL = packageRoot.appendingPathComponent("data/public/ans_buyers_guide_categories.csv")
        let relationshipsURL = packageRoot.appendingPathComponent("data/public/ans_buyers_guide_company_categories.csv")
        let manifestURL = packageRoot.appendingPathComponent("data/public/ans_buyers_guide_manifest.json")
        let secMatchesURL = packageRoot.appendingPathComponent("data/public/sec_company_ticker_matches.csv")
        let nrcInspectionsURL = packageRoot.appendingPathComponent("data/public/nrc_vendor_inspection_reports.csv")
        let asmeCertificatesURL = packageRoot.appendingPathComponent("data/public/asme_nuclear_certificates.csv")
        let asmeNQA1URL = packageRoot.appendingPathComponent("data/public/asme_nqa1_certification_program.csv")
        let reactorProjectRelationshipsURL = packageRoot.appendingPathComponent("data/public/reactor_project_relationships.csv")
        let neiComponentMapURL = packageRoot.appendingPathComponent("data/public/nei_component_map.csv")
        let iaeaPRISProjectReferencesURL = packageRoot.appendingPathComponent("data/public/iaea_pris_project_references.csv")
        let companies = try String(contentsOf: companiesURL, encoding: .utf8)
        let categories = try String(contentsOf: categoriesURL, encoding: .utf8)
        let relationships = try String(contentsOf: relationshipsURL, encoding: .utf8)
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)
        let secMatches = try String(contentsOf: secMatchesURL, encoding: .utf8)
        let nrcInspections = try String(contentsOf: nrcInspectionsURL, encoding: .utf8)
        let asmeCertificates = try String(contentsOf: asmeCertificatesURL, encoding: .utf8)
        let asmeNQA1 = try String(contentsOf: asmeNQA1URL, encoding: .utf8)
        let reactorProjectRelationships = try String(contentsOf: reactorProjectRelationshipsURL, encoding: .utf8)
        let neiComponentMap = try String(contentsOf: neiComponentMapURL, encoding: .utf8)
        let iaeaPRISProjectReferences = try String(contentsOf: iaeaPRISProjectReferencesURL, encoding: .utf8)

        XCTAssertGreaterThanOrEqual(companies.split(whereSeparator: \.isNewline).count, 641)
        XCTAssertGreaterThanOrEqual(categories.split(whereSeparator: \.isNewline).count, 2_453)
        XCTAssertGreaterThanOrEqual(relationships.split(whereSeparator: \.isNewline).count, 29_615)
        XCTAssertTrue(manifest.contains("\"company_count\": 640"))
        XCTAssertTrue(manifest.contains("\"category_count\": 2452"))
        XCTAssertTrue(manifest.contains("\"company_category_relationship_count\": 29614"))
        XCTAssertTrue(companies.contains("company:westinghouse-electric-co-llc,Westinghouse Electric Co. LLC"))
        XCTAssertTrue(companies.contains("company:framatome-inc,Framatome Inc."))
        XCTAssertTrue(companies.contains("company:bwx-technologies-inc,\"BWX Technologies, Inc.\""))
        XCTAssertTrue(companies.contains("company:mirion-technologies-inc,\"Mirion Technologies, Inc.\",company,public,MIR,NYSE"))
        XCTAssertTrue(categories.contains("component:ans-bg-790,Laser Decontamination"))
        XCTAssertTrue(categories.contains("component:ans-bg-3111,Waste Management Services"))
        XCTAssertTrue(relationships.contains("company:westinghouse-electric-co-llc,Westinghouse Electric Co. LLC"))
        XCTAssertTrue(relationships.contains("source:ans:bg:profile-509,https://www.ans.org/news/bg/companies/profile-509"))
        XCTAssertGreaterThanOrEqual(secMatches.split(whereSeparator: \.isNewline).count, 233)
        XCTAssertTrue(secMatches.contains("row_type,entity_id,canonical_name,security_entity_id"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:aecon,AECON,security:aegxf-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:asp-isotopes-inc,ASP Isotopes Inc.,security:aspi-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:f3-uranium-corp,F3 Uranium Corp.,security:fuuff-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:abb-ltd,ABB Ltd,security:abbny-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:nucor-corp,Nucor Corp,security:nue-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:monolithic-power-systems-inc,Monolithic Power Systems Inc,security:mpwr-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:korea-electric-power-corp,Korea Electric Power Corp,security:kep-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:x-energy-inc,\"X-Energy, Inc.\",security:xe-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:general-dynamics-corp,General Dynamics Corp,security:gd-listed-security"))
        XCTAssertTrue(secMatches.contains("direct_issuer_match,company:siemens-energy-ag,Siemens Energy AG,security:smery-listed-security"))
        XCTAssertTrue(secMatches.contains("public_parent_exposure_lead,company:ge-vernova-inc,GE Vernova Inc.,security:gev-listed-security"))
        XCTAssertTrue(secMatches.contains("public_parent_exposure_lead,company:korea-electric-power-corp,Korea Electric Power Corp,security:kep-listed-security"))
        XCTAssertTrue(secMatches.contains("public_parent_exposure_lead,company:emerson-electric-co,Emerson Electric Co,security:emr-listed-security"))
        XCTAssertTrue(secMatches.contains("public_parent_exposure_lead,company:l3harris-technologies-inc,\"L3Harris Technologies, Inc.\",security:lhx-listed-security"))
        XCTAssertTrue(secMatches.contains("public_parent_exposure_lead,company:mirion-technologies-inc,\"Mirion Technologies, Inc.\",security:mir-listed-security"))
        XCTAssertTrue(secMatches.contains("public_parent_exposure_lead,company:brookfield-corp,Brookfield Corp,security:bn-listed-security"))
        XCTAssertTrue(secMatches.contains("company:westinghouse-electric-co-llc,Westinghouse Electric Co. LLC"))
        XCTAssertTrue(secMatches.contains("company:ge-hitachi-nuclear-energy,GE Hitachi Nuclear Energy"))
        XCTAssertTrue(secMatches.contains("company:aecon,AECON,security:aegxf-listed-security"))
        XCTAssertTrue(secMatches.contains("company:bwx-technologies-inc,\"BWX Technologies, Inc.\",security:bwxt-listed-security"))
        XCTAssertTrue(secMatches.contains("company:centrus-energy-corp,Centrus Energy Corp.,security:leu-listed-security"))
        XCTAssertTrue(secMatches.contains("company:deep-fission,Deep Fission,security:fisn-listed-security"))
        XCTAssertTrue(secMatches.contains("company:ihi-corporation,IHI Corporation,security:ihicf-listed-security"))
        XCTAssertTrue(secMatches.contains("company:southern-company,Southern Company,security:so-listed-security"))
        XCTAssertTrue(secMatches.contains("https://www.sec.gov/files/company_tickers_exchange.json"))
        XCTAssertGreaterThanOrEqual(nrcInspections.split(whereSeparator: \.isNewline).count, 26)
        XCTAssertTrue(nrcInspections.contains("company:westinghouse-electric-co-llc,Westinghouse Electric Co. LLC,company,US,Westinghouse Electric Company,2026-01-13,ML25352A091"))
        XCTAssertTrue(nrcInspections.contains("company:doosan-enerbility,Doosan Enerbility,company,KR,Doosan Enerbility,2024-07-08,ML24177A154"))
        XCTAssertTrue(nrcInspections.contains("https://www.nrc.gov/docs/ML2333/ML23331A790.pdf"))
        XCTAssertGreaterThanOrEqual(asmeCertificates.split(whereSeparator: \.isNewline).count, 403)
        XCTAssertTrue(asmeCertificates.contains("company:valcor-engineering-corp,Valcor Engineering Corp.,Valcor Engineering Corporation,USA,certification:asme-n,N,Nuclear Components,N-1076"))
        XCTAssertTrue(asmeCertificates.contains("company:westinghouse-electric-company-llc,Westinghouse Electric Company LLC,Westinghouse Electric Company LLC,USA,certification:asme-n,N,Nuclear Components,N-1149"))
        XCTAssertTrue(asmeCertificates.contains("company:curtiss-wright,Curtiss-Wright,Curtiss-Wright Flow Control Corporation,USA,certification:asme-nv,NV,Nuclear Safety Relief Valves,N-1949"))
        XCTAssertTrue(asmeCertificates.contains("https://caconnect.asme.org/directory"))
        XCTAssertGreaterThanOrEqual(asmeNQA1.split(whereSeparator: \.isNewline).count, 2)
        XCTAssertTrue(asmeNQA1.contains("certification:asme-nqa-1-quality-program-certificate,ASME NQA-1 Quality Program Certificate,ASME"))
        XCTAssertTrue(asmeNQA1.contains("https://www.asme.org/certification-accreditation/nuclear-quality-assurance-nqa1-certification"))
        XCTAssertGreaterThanOrEqual(reactorProjectRelationships.split(whereSeparator: \.isNewline).count, 26)
        XCTAssertTrue(reactorProjectRelationships.contains("reactor_project:vogtle-unit-3,Vogtle Unit 3,uses_reactor_design,reactor_design:ap1000"))
        XCTAssertTrue(reactorProjectRelationships.contains("company:doosan-enerbility,Doosan Enerbility,participates_in_project,reactor_project:vogtle-unit-3"))
        XCTAssertTrue(reactorProjectRelationships.contains("reactor_project:darlington-smr,Darlington SMR,uses_reactor_design,reactor_design:bwrx-300"))
        XCTAssertTrue(reactorProjectRelationships.contains("company:aecon,AECON,participates_in_project,reactor_project:darlington-smr"))
        XCTAssertTrue(reactorProjectRelationships.contains("reactor_project:kemmerer-unit-1,Kemmerer Unit 1,uses_reactor_design,reactor_design:natrium"))
        XCTAssertTrue(reactorProjectRelationships.contains("reactor_project:sizewell-c,Sizewell C,uses_reactor_design,reactor_design:epr"))
        XCTAssertTrue(reactorProjectRelationships.contains("https://www.energy.gov/edf/vogtle"))
        XCTAssertTrue(reactorProjectRelationships.contains("https://www.opg.com/projects-services/projects/nuclear/smr/darlington-smr"))
        XCTAssertGreaterThanOrEqual(neiComponentMap.split(whereSeparator: \.isNewline).count, 37)
        XCTAssertTrue(neiComponentMap.contains("component:nei-reactor-coolant-pump,Reactor Coolant Pump,component:nei-nuclear-island"))
        XCTAssertTrue(neiComponentMap.contains("component:nei-large-forgings,Large Forgings,component:nei-construction-and-site-services"))
        XCTAssertTrue(neiComponentMap.contains("source:nei:new-nuclear-components-map"))
        XCTAssertGreaterThanOrEqual(iaeaPRISProjectReferences.split(whereSeparator: \.isNewline).count, 3)
        XCTAssertTrue(iaeaPRISProjectReferences.contains("reactor_project:vogtle-unit-3,VOGTLE-3,PWR,Operational,Waynesboro,1117,1250,2023-03-31"))
        XCTAssertTrue(iaeaPRISProjectReferences.contains("reactor_project:vogtle-unit-4,VOGTLE-4,PWR,Operational,Waynesboro,1117,1250,2024-03-06"))
        XCTAssertTrue(iaeaPRISProjectReferences.contains("https://pris.iaea.org/PRIS/CountryStatistics/CountryDetails.aspx?current=US"))
        XCTAssertFalse(companies.contains("https://www.ans.org/news/bg/,"))
    }

    func testDemoSeedRefreshesMigratedInvestorMetadata() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()
        try database.dbQueue.write { db in
            try db.execute(
                sql: "UPDATE entities SET manual_market_cap_usd = NULL WHERE id = ?",
                arguments: ["company:atlas-forge-works"]
            )
        }

        try database.seedDemoIfNeeded()

        XCTAssertEqual(try database.entity(id: "company:atlas-forge-works")?.manualMarketCapUSD, 2_400_000_000)
    }

    func testStoreValidationCatchesDataPolicyViolations() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        try database.dbQueue.write { db in
            try db.execute(sql: """
                INSERT INTO entities (
                    id, canonical_name, entity_type, public_status, ticker, created_at, updated_at
                ) VALUES (
                    'company:AFW', 'Ticker ID Example', 'company', 'public', 'AFW',
                    '2026-01-15T00:00:00Z', '2026-01-15T00:00:00Z'
                )
                """)
            try db.execute(sql: """
                INSERT INTO sources (
                    id, title, source_type, publisher, access_date, url, trust_level
                ) VALUES (
                    'source:bad-url', 'Bad URL', 'article', 'Contributor',
                    '2026-01-15T00:00:00Z', 'HTTPS://EXAMPLE.INVALID/path/?utm_source=x#frag', 20
                )
                """)
            try db.execute(sql: """
                INSERT INTO relationships (
                    id, subject_entity_id, predicate, relationship_scope, confidence_score, confidence_tier,
                    review_status, created_at, updated_at
                ) VALUES
                    ('rel:bad-cert', 'company:atlas-forge-works', 'certified_for', 'demo', 55, 'qualified_or_capable', 'accepted', '2026-01-15T00:00:00Z', '2026-01-15T00:00:00Z'),
                    ('rel:bad-component', 'company:atlas-forge-works', 'supplies_component', 'demo', 55, 'qualified_or_capable', 'accepted', '2026-01-15T00:00:00Z', '2026-01-15T00:00:00Z'),
                    ('rel:bad-tier', 'company:atlas-forge-works', 'mentions', 'demo', 55, 'unverified', 'accepted', '2026-01-15T00:00:00Z', '2026-01-15T00:00:00Z'),
                    ('rel:bad-inferred', 'company:atlas-forge-works', 'likely_related_to', 'demo', 70, 'strong_public_evidence', 'accepted', '2026-01-15T00:00:00Z', '2026-01-15T00:00:00Z')
                """)
        }

        let errors = try database.validateEvidenceCoverage()
        XCTAssertTrue(errors.contains(.entityIDNotStable("company:AFW")))
        XCTAssertTrue(errors.contains(.tickerUsedAsEntityID("company:AFW")))
        XCTAssertTrue(errors.contains(.sourceURLNotNormalized("source:bad-url")))
        XCTAssertTrue(errors.contains(.certificationRelationshipMissingCertification("rel:bad-cert")))
        XCTAssertTrue(errors.contains(.componentRelationshipMissingComponent("rel:bad-component")))
        XCTAssertTrue(errors.contains(.relationshipConfidenceTierMismatch("rel:bad-tier")))
        XCTAssertTrue(errors.contains(.inferredRelationshipConfidenceTooHigh("rel:bad-inferred")))
    }

    func testAcceptedImportWritesEvidenceBackedRelationship() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let draft = ClaimDraft(
            id: "draft:pump",
            subjectName: "Pump Works",
            predicate: .suppliesComponent,
            componentName: "Reactor coolant pump",
            sourceTitle: "Local public CSV",
            sourceURL: URL(string: "https://example.invalid/public-csv"),
            publisher: "Contributor",
            evidenceType: .industryDirectory,
            quote: "Synthetic import row.",
            status: .accepted
        )

        XCTAssertEqual(try database.importAcceptedClaims([draft]), 1)
        XCTAssertTrue(try database.searchEntities("Pump Works").contains { $0.canonicalName == "Pump Works" })
        XCTAssertTrue(try database.validateEvidenceCoverage().isEmpty)
    }

    func testAcceptedImportEnrichesExistingCompanyMarketMetadata() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let before = try XCTUnwrap(try database.entity(id: "company:a-a-coatings"))
        XCTAssertEqual(before.publicStatus, .unknown)
        XCTAssertNil(before.ticker)
        XCTAssertNil(before.exchange)

        let draft = ClaimDraft(
            id: "draft:sec-a-a-coatings",
            subjectName: "A&A Coatings",
            subjectEntityID: "company:a-a-coatings",
            subjectPublicStatus: .public,
            subjectTicker: "AACT",
            subjectExchange: "NYSE",
            predicate: .mentions,
            objectName: "AACT listed security",
            objectEntityID: "security:aact-listed-security",
            objectEntityType: .security,
            objectPublicStatus: .public,
            objectTicker: "AACT",
            objectExchange: "NYSE",
            sourceTitle: "SEC EDGAR company_tickers_exchange.json",
            sourceURL: URL(string: "https://www.sec.gov/files/company_tickers_exchange.json"),
            publisher: "U.S. Securities and Exchange Commission",
            evidenceType: .companyFiling,
            quote: "SEC company_tickers_exchange.json lists A&A Coatings with ticker AACT on NYSE.",
            confidenceScore: 75,
            status: .accepted
        )

        XCTAssertEqual(try database.importAcceptedClaims([draft]), 1)

        let after = try XCTUnwrap(try database.entity(id: "company:a-a-coatings"))
        XCTAssertEqual(after.canonicalName, before.canonicalName)
        XCTAssertEqual(after.publicStatus, .public)
        XCTAssertEqual(after.ticker, "AACT")
        XCTAssertEqual(after.exchange, "NYSE")

        let security = try XCTUnwrap(try database.entity(id: "security:aact-listed-security"))
        XCTAssertEqual(security.entityType, .security)
        XCTAssertEqual(security.publicStatus, .public)
        XCTAssertEqual(security.ticker, "AACT")

        let summaries = try database.relationshipSummaries(entityID: "company:a-a-coatings")
        XCTAssertTrue(summaries.contains { summary in
            summary.predicate == .mentions
                && summary.targetID == "security:aact-listed-security"
                && summary.evidenceCount == 1
        })
        XCTAssertTrue(try database.validateEvidenceCoverage().isEmpty)
    }

    func testInvalidAcceptedImportDoesNotPartiallyWrite() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let valid = ClaimDraft(
            id: "draft:valid-atomic-widget",
            subjectName: "Atomic Widget Works",
            predicate: .suppliesComponent,
            componentName: "Large forgings",
            sourceTitle: "Local validation test",
            sourceURL: URL(string: "https://example.invalid/valid-import"),
            publisher: "Contributor",
            evidenceType: .industryDirectory,
            quote: "Synthetic valid row.",
            status: .accepted
        )
        let invalid = ClaimDraft(
            id: "draft:invalid-missing-certification",
            subjectName: "Bad Certification Row",
            predicate: .certifiedFor,
            componentName: "Large forgings",
            sourceTitle: "Invalid local validation test",
            publisher: "Contributor",
            evidenceType: .certificationRecord,
            status: .accepted
        )

        XCTAssertThrowsError(try database.importAcceptedClaims([valid, invalid])) { error in
            guard case let ImportValidationError.invalidDrafts(drafts) = error else {
                return XCTFail("Unexpected error: \(error)")
            }
            XCTAssertEqual(drafts.first?.id, "draft:invalid-missing-certification")
            XCTAssertTrue(drafts.first?.errors.contains("Certification relationships must link to a certification") == true)
        }

        XCTAssertFalse(try database.searchEntities("Atomic Widget Works").contains { $0.canonicalName == "Atomic Widget Works" })
        XCTAssertFalse(try database.searchEntities("Bad Certification Row").contains { $0.canonicalName == "Bad Certification Row" })
        XCTAssertTrue(try database.validateEvidenceCoverage().isEmpty)
    }

    func testRelationshipSummariesAndPublicEquityCandidates() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let summaries = try database.relationshipSummaries(entityID: "company:atlas-forge-works")
        XCTAssertTrue(summaries.contains { summary in
            summary.targetID == "component:large-forgings"
                && summary.predicate == .suppliesComponent
                && summary.evidenceCount == 1
        })

        let candidates = try database.publicEquityCandidates(minimumConfidence: 50)
        XCTAssertGreaterThanOrEqual(candidates.count, 180)
        XCTAssertFalse(candidates.contains { $0.entity.entityType == .security })
        XCTAssertEqual(candidates.map(\.researchScore), candidates.map(\.researchScore).sorted(by: >))
        let atlas = try XCTUnwrap(candidates.first { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertEqual(atlas.entity.ticker, "AFW")
        XCTAssertEqual(atlas.entity.manualMarketCapUSD, 2_400_000_000)
        XCTAssertTrue(atlas.componentNames.contains("Large forgings"))
        XCTAssertGreaterThanOrEqual(atlas.evidenceCount, 1)
        XCTAssertGreaterThan(atlas.researchScore, 0)
        XCTAssertFalse(atlas.rankingSignals.isEmpty)

        let forgingCandidates = try database.publicEquityCandidates(minimumConfidence: 50, componentQuery: "forgings")
        XCTAssertTrue(forgingCandidates.contains { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertFalse(forgingCandidates.contains { $0.entity.id == "company:northstar-utility" })
        XCTAssertFalse(forgingCandidates.contains { $0.componentNames.isEmpty })

        let largeCaps = try database.publicEquityCandidates(minimumConfidence: 50, minimumManualMarketCapUSD: 2_000_000_000)
        XCTAssertTrue(largeCaps.contains { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertFalse(largeCaps.contains { $0.entity.id == "company:northstar-utility" })

        let smallerCaps = try database.publicEquityCandidates(minimumConfidence: 50, maximumManualMarketCapUSD: 1_000_000_000)
        XCTAssertTrue(smallerCaps.contains { $0.entity.id == "company:northstar-utility" })
        XCTAssertFalse(smallerCaps.contains { $0.entity.id == "company:atlas-forge-works" })

        let recentEvidence = try database.recentEvidence(entityID: "company:atlas-forge-works", limit: 2)
        XCTAssertTrue(recentEvidence.contains { $0.source.id == "source:demo:synthetic-not-public-fact" })

        let bwxt = try XCTUnwrap(candidates.first { $0.entity.id == "company:bwx-technologies-inc" })
        XCTAssertEqual(bwxt.entity.ticker, "BWXT")
        XCTAssertEqual(bwxt.qualifiedSourceCount, 0)
        XCTAssertTrue(bwxt.componentNames.contains("Carbon Steel, Seamless"))
        XCTAssertFalse(bwxt.componentNames.contains("Seamless"))
        XCTAssertTrue(bwxt.rankingSignals.contains { $0.contains("evidence") })
        let seamlessCandidates = try database.publicEquityCandidates(minimumConfidence: 50, componentQuery: "carbon seamless")
        XCTAssertTrue(seamlessCandidates.contains { $0.entity.id == "company:bwx-technologies-inc" })
        let geVernova = try XCTUnwrap(candidates.first { $0.entity.id == "company:ge-vernova-inc" })
        XCTAssertEqual(geVernova.entity.ticker, "GEV")
        XCTAssertFalse(geVernova.componentNames.isEmpty)
        let aspIsotopes = try XCTUnwrap(candidates.first { $0.entity.id == "company:asp-isotopes-inc" })
        XCTAssertEqual(aspIsotopes.entity.ticker, "ASPI")
        let koreaElectric = try XCTUnwrap(candidates.first { $0.entity.id == "company:korea-electric-power-corp" })
        XCTAssertEqual(koreaElectric.entity.ticker, "KEP")
        let koreaElectricSummaries = try database.relationshipSummaries(entityID: "company:korea-electric-power-corp")
        XCTAssertTrue(koreaElectricSummaries.contains { summary in
            summary.targetID == "company:kepco-engineering-construction-company-inc"
                && summary.confidenceScore == 55
        })

        let exposureQualifiedCandidates = try database.publicEquityCandidates(minimumConfidence: 50, requiresQualifiedSource: true)
        XCTAssertFalse(exposureQualifiedCandidates.contains { $0.entity.id == "company:bwx-technologies-inc" })
        let thermo = try XCTUnwrap(exposureQualifiedCandidates.first { $0.entity.id == "company:thermo-fisher-scientific" })
        XCTAssertEqual(thermo.entity.ticker, "TMO")
        XCTAssertGreaterThanOrEqual(thermo.qualifiedSourceCount, 1)
        XCTAssertTrue(thermo.rankingSignals.contains { $0.contains("regulator/cert/filing") })
        let curtissWright = try XCTUnwrap(exposureQualifiedCandidates.first { $0.entity.id == "company:curtiss-wright" })
        XCTAssertEqual(curtissWright.entity.ticker, "CW")
        XCTAssertGreaterThanOrEqual(curtissWright.qualifiedSourceCount, 2)
        let curtissSummaries = try database.relationshipSummaries(entityID: "company:curtiss-wright")
        XCTAssertTrue(curtissSummaries.contains { summary in
            summary.predicate == .certifiedFor
                && summary.targetLabel == "ASME NV"
                && summary.bestSourceTrust == 88
        })
        let doosanSummaries = try database.relationshipSummaries(entityID: "company:doosan-enerbility")
        XCTAssertTrue(doosanSummaries.contains { summary in
            summary.predicate == .participatesInProject
                && summary.targetID == "reactor_project:vogtle-unit-3"
                && summary.confidenceScore == 90
        })
        let geHitachiSummaries = try database.relationshipSummaries(entityID: "company:ge-hitachi-nuclear-energy")
        XCTAssertTrue(geHitachiSummaries.contains { summary in
            summary.predicate == .participatesInProject
                && summary.targetID == "reactor_project:darlington-smr"
                && summary.confidenceScore == 90
        })
        let thermoSummaries = try database.relationshipSummaries(entityID: "company:thermo-fisher-scientific")
        XCTAssertTrue(thermoSummaries.contains { summary in
            summary.predicate == .inspectedBy
                && summary.targetLabel == "U.S. Nuclear Regulatory Commission"
                && summary.bestSourceTrust == 90
        })

        let nrcDraft = ClaimDraft(
            id: "draft:nrc-qualified-source",
            subjectName: "Atlas Forge Works",
            subjectEntityID: "company:atlas-forge-works",
            predicate: .suppliesComponent,
            componentName: "Large forgings",
            componentID: "component:large-forgings",
            sourceTitle: "NRC supplier QA inspection",
            sourceURL: URL(string: "https://example.invalid/nrc-qualified-source"),
            publisher: "NRC",
            evidenceType: .regulatoryInspection,
            quote: "Synthetic regulator row for source-quality filtering.",
            confidenceScore: 72,
            status: .accepted
        )
        XCTAssertEqual(try database.importAcceptedClaims([nrcDraft]), 1)

        let qualifiedCandidates = try database.publicEquityCandidates(minimumConfidence: 50, requiresQualifiedSource: true)
        let qualifiedAtlas = try XCTUnwrap(qualifiedCandidates.first { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertGreaterThanOrEqual(qualifiedAtlas.qualifiedSourceCount, 1)

        let evidence = try database.entityEvidenceDetails(entityID: "company:atlas-forge-works")
        XCTAssertEqual(evidence.first?.source.title, "NRC supplier QA inspection")
    }

    func testGraphFiltersByCountryAndConfidenceTier() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let canada = try database.loadGraph(filters: GraphFilters(countryCodes: ["CA"], minimumConfidence: 0))
        XCTAssertTrue(canada.nodes.contains { $0.id == "company:isotope-valve-systems" })
        XCTAssertTrue(canada.edges.allSatisfy { edge in
            edge.sourceID == "company:isotope-valve-systems" || edge.targetID == "company:isotope-valve-systems"
        })

        let qualified = try database.loadGraph(filters: GraphFilters(minimumConfidence: 0, confidenceTiers: [.qualifiedOrCapable]))
        XCTAssertFalse(qualified.edges.isEmpty)
        XCTAssertTrue(qualified.edges.allSatisfy { $0.confidenceTier == .qualifiedOrCapable })
    }

    func testCatalogSearchReturnsNonEntityCategories() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let componentResults = try database.searchCatalog("forgings")
        XCTAssertTrue(componentResults.contains { $0.category == .component && $0.componentID == "component:large-forgings" })

        let certificationResults = try database.searchCatalog("NQA")
        XCTAssertTrue(certificationResults.contains { $0.category == .certification && $0.certificationID == "certification:nqa-1-quality-program" })

        let sourceResults = try database.searchCatalog("Synthetic demo data")
        XCTAssertTrue(sourceResults.contains { $0.category == .source && $0.relationshipID != nil })

        let watchlistResults = try database.searchCatalog("bottleneck")
        XCTAssertTrue(watchlistResults.contains { $0.category == .watchlistNote && $0.entityID == "company:atlas-forge-works" })
    }

    func testGraphSearchMatchesSourceAndEvidenceText() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let bySource = try database.loadGraph(filters: GraphFilters(searchQuery: "Synthetic demo data", minimumConfidence: 0))
        XCTAssertFalse(bySource.edges.isEmpty)
        XCTAssertTrue(bySource.edges.allSatisfy { $0.sourceCount > 0 })
        XCTAssertTrue(bySource.nodes.contains { $0.isHighlighted })
    }

    func testDuplicateEntityCandidatesCanMergeImportedCompany() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let draft = ClaimDraft(
            id: "draft:duplicate-forge",
            subjectName: "Atlas Forge Works Inc",
            predicate: .suppliesComponent,
            componentName: "Large forgings",
            sourceTitle: "Local duplicate test",
            sourceURL: URL(string: "https://example.invalid/duplicate"),
            publisher: "Contributor",
            evidenceType: .industryDirectory,
            quote: "Synthetic duplicate row.",
            status: .accepted
        )

        XCTAssertEqual(try database.importAcceptedClaims([draft]), 1)
        let candidate = try XCTUnwrap(try database.duplicateEntityCandidates().first { candidate in
            candidate.primary.id == "company:atlas-forge-works"
                && candidate.duplicate.id == "company:atlas-forge-works-inc"
        })

        try database.mergeEntities(primaryID: candidate.primary.id, duplicateID: candidate.duplicate.id)
        XCTAssertNil(try database.entity(id: "company:atlas-forge-works-inc"))
        XCTAssertTrue(try database.relationshipSummaries(entityID: "company:atlas-forge-works").contains { summary in
            summary.predicate == .suppliesComponent && summary.targetID == "component:large-forgings"
        })
        XCTAssertTrue(try database.validateEvidenceCoverage().isEmpty)
    }

    func testWatchlistPersistsAndExportWritesFiles() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()
        try database.addOrUpdateWatchlist(entityID: "company:isotope-valve-systems", thesisNote: "Valve note", openQuestions: "Need source", tags: ["valves"])

        let watchlist = try database.watchlist()
        XCTAssertTrue(watchlist.contains { $0.entity.id == "company:isotope-valve-systems" && $0.item.thesisNote == "Valve note" })

        let snapshot = try database.loadGraph(filters: GraphFilters(
            searchQuery: "Synthetic demo data",
            minimumConfidence: 0,
            includeInferred: true
        ))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let urls = try database.exportSnapshot(snapshot, to: directory)
        XCTAssertEqual(urls.count, 7)
        XCTAssertEqual(Set(urls.map(\.lastPathComponent)), [
            "selected-graph.json",
            "nodes.csv",
            "edges.csv",
            "relationships.csv",
            "evidence.csv",
            "sources.csv",
            "selected-graph.graphml"
        ])
        for url in urls {
            XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        }

        let packageData = try Data(contentsOf: directory.appendingPathComponent("selected-graph.json"))
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let package = try decoder.decode(SelectedGraphExportPackage.self, from: packageData)
        XCTAssertEqual(package.snapshot.edges.count, snapshot.edges.count)
        XCTAssertFalse(package.relationships.isEmpty)
        XCTAssertFalse(package.evidence.isEmpty)
        XCTAssertFalse(package.sources.isEmpty)

        let evidenceCSV = try String(contentsOf: directory.appendingPathComponent("evidence.csv"), encoding: .utf8)
        XCTAssertTrue(evidenceCSV.contains("relationship_id,source_id,evidence_type"))
        XCTAssertTrue(evidenceCSV.contains("Synthetic demo claim"))

        let edgesCSV = try String(contentsOf: directory.appendingPathComponent("edges.csv"), encoding: .utf8)
        XCTAssertTrue(edgesCSV.contains("source_titles"))
        XCTAssertTrue(edgesCSV.contains("Synthetic demo data - not a public supplier claim"))

        let sourcesCSV = try String(contentsOf: directory.appendingPathComponent("sources.csv"), encoding: .utf8)
        XCTAssertTrue(sourcesCSV.contains("title,source_type,publisher"))
        XCTAssertTrue(sourcesCSV.contains("Nuclear Supply Atlas demo dataset"))

        let graphML = try String(contentsOf: directory.appendingPathComponent("selected-graph.graphml"), encoding: .utf8)
        XCTAssertTrue(graphML.contains("<graphml"))
        XCTAssertTrue(graphML.contains("<key id=\"confidence_score\""))
        XCTAssertTrue(graphML.contains("rel:demo:atlas-forge-large-forgings"))
        XCTAssertTrue(graphML.contains("Synthetic demo data - not a public supplier claim"))
    }
}
