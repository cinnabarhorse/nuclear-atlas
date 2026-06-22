import CoreModels
import Foundation
@testable import GraphStore
import Views
import XCTest

@MainActor
final class AtlasAppModelTests: XCTestCase {
    func testRelationshipLabelResolvesTargetOutsideCurrentGraph() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()
        let model = AtlasAppModel(database: database)
        try model.refreshStaticData()

        let summary = try XCTUnwrap(try database.relationshipSummaries(entityID: "company:atlas-forge-works").first { summary in
            summary.targetID == "component:large-forgings"
        })
        let relationship = try XCTUnwrap(try database.relationship(id: summary.id))

        XCTAssertEqual(model.relationshipLabel(relationship), "Atlas Forge Works supplies component Large forgings")
    }

    func testPathfinderCanTargetComponentNodes() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        XCTAssertTrue(model.pathTargetOptions.contains { option in
            option.id == "component:large-forgings" && option.kind == .component
        })

        model.focusNode(id: "company:atlas-forge-works")
        model.pathStartID = "company:atlas-forge-works"
        model.pathEndID = "component:large-forgings"
        model.findPath()

        XCTAssertEqual(model.pathResults.first?.nodeIDs, ["company:atlas-forge-works", "component:large-forgings"])
    }

    func testPathfinderCanTraceDoosanToAP1000Projects() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        XCTAssertTrue(model.pathTargetOptions.contains { option in
            option.id == "reactor_design:ap1000" && option.kind == .reactorDesign
        })

        model.pathStartID = "company:doosan-enerbility"
        model.pathEndID = "reactor_design:ap1000"
        model.findPath()

        let path = try XCTUnwrap(model.pathResults.first)
        XCTAssertEqual(path.nodeIDs.first, "company:doosan-enerbility")
        XCTAssertEqual(path.nodeIDs.last, "reactor_design:ap1000")
        XCTAssertTrue(path.nodeIDs.contains("reactor_project:vogtle-unit-3") || path.nodeIDs.contains("reactor_project:vogtle-unit-4"))
        XCTAssertGreaterThanOrEqual(path.minimumConfidence, 90)
    }

    func testPathfinderEndpointSearchSelectsMatchingOptions() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        model.pathStartQuery = "doosan"
        model.updatePathStartQuerySelection()
        XCTAssertEqual(model.filteredPathStartOptions.map(\.id), ["company:doosan-enerbility"])
        XCTAssertEqual(model.pathStartID, "company:doosan-enerbility")

        model.pathEndQuery = "AP1000"
        model.updatePathEndQuerySelection()
        XCTAssertEqual(model.filteredPathTargetOptions.map(\.id), ["reactor_design:ap1000"])
        XCTAssertEqual(model.pathEndID, "reactor_design:ap1000")

        model.findPath()
        let path = try XCTUnwrap(model.pathResults.first)
        XCTAssertEqual(path.nodeIDs.first, "company:doosan-enerbility")
        XCTAssertEqual(path.nodeIDs.last, "reactor_design:ap1000")
    }

    func testPathfinderCanTraceAdvancedProjectDesigns() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        XCTAssertTrue(model.pathTargetOptions.contains { option in
            option.id == "reactor_design:bwrx-300" && option.kind == .reactorDesign
        })
        XCTAssertTrue(model.pathTargetOptions.contains { option in
            option.id == "reactor_design:natrium" && option.kind == .reactorDesign
        })

        model.pathStartID = "company:aecon"
        model.pathEndID = "reactor_design:bwrx-300"
        model.findPath()

        let bwrxPath = try XCTUnwrap(model.pathResults.first)
        XCTAssertEqual(bwrxPath.nodeIDs.first, "company:aecon")
        XCTAssertEqual(bwrxPath.nodeIDs.last, "reactor_design:bwrx-300")
        XCTAssertTrue(bwrxPath.nodeIDs.contains("reactor_project:darlington-smr"))
        XCTAssertGreaterThanOrEqual(bwrxPath.minimumConfidence, 88)

        model.pathStartID = "company:terrapower-llc"
        model.pathEndID = "reactor_design:natrium"
        model.findPath()

        let natriumPath = try XCTUnwrap(model.pathResults.first)
        XCTAssertEqual(natriumPath.nodeIDs.first, "company:terrapower-llc")
        XCTAssertEqual(natriumPath.nodeIDs.last, "reactor_design:natrium")
        XCTAssertTrue(natriumPath.nodeIDs.contains("reactor_project:kemmerer-unit-1"))
        XCTAssertGreaterThanOrEqual(natriumPath.minimumConfidence, 95)
    }

    func testPathfinderSearchesLocalGraphWhenVisibleGraphIsFiltered() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        model.searchQuery = "BWRX-300"
        model.applyFilters()
        XCTAssertFalse(model.graph.nodes.contains { $0.id == "company:aecon" })

        model.pathStartID = "company:aecon"
        model.pathEndID = "reactor_design:bwrx-300"
        model.findPath()

        let path = try XCTUnwrap(model.pathResults.first)
        XCTAssertEqual(path.nodeIDs, [
            "company:aecon",
            "reactor_project:darlington-smr",
            "reactor_design:bwrx-300"
        ])
        XCTAssertTrue(model.graph.nodes.contains { $0.id == "company:aecon" })
        XCTAssertEqual(model.searchQuery, "")
        XCTAssertEqual(model.filters.selectedEntityID, "company:aecon")
    }

    func testPublicEquityMarketCapFilterAndWatchlistContext() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        XCTAssertGreaterThanOrEqual(model.coverageStats.companyCount, PublicSeedDataset.minimumCompanyEntityCount)
        XCTAssertGreaterThanOrEqual(model.coverageStats.publicCompanyCount, PublicMarketSeedDataset.listingCount)
        XCTAssertGreaterThanOrEqual(model.coverageStats.marketLinkedCompanyCount, 80)
        XCTAssertEqual(model.publicEquityCandidates.map(\.researchScore), model.publicEquityCandidates.map(\.researchScore).sorted(by: >))
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:northstar-utility" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:aecon" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:deep-fission" })

        model.publicEquityMinimumMarketCapMillions = "2,000"
        model.applyPublicEquityFilters()

        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertFalse(model.publicEquityCandidates.contains { $0.entity.id == "company:northstar-utility" })

        let context = try XCTUnwrap(model.watchlistContext["company:atlas-forge-works"])
        XCTAssertTrue(context.keyComponents.contains { $0.contains("Large forgings") })
        XCTAssertFalse(context.recentEvidence.isEmpty)

        model.publicEquityRequiresQualifiedSource = true
        model.applyPublicEquityFilters()
        XCTAssertTrue(model.publicEquityCandidates.isEmpty)

        model.publicEquityMinimumMarketCapMillions = ""
        model.applyPublicEquityFilters()
        XCTAssertFalse(model.publicEquityCandidates.contains { $0.entity.id == "company:bwx-technologies-inc" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:thermo-fisher-scientific" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:curtiss-wright" })
        let thermo = try XCTUnwrap(model.publicEquityCandidates.first { $0.entity.id == "company:thermo-fisher-scientific" })
        XCTAssertGreaterThan(thermo.researchScore, 0)
        XCTAssertTrue(thermo.rankingSignals.contains { $0.contains("regulator/cert/filing") })
    }

    func testCompanySelectionLoadsEvidenceSortedByStrength() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()
        let draft = ClaimDraft(
            id: "draft:model-nrc-qualified-source",
            subjectName: "Atlas Forge Works",
            subjectEntityID: "company:atlas-forge-works",
            predicate: .suppliesComponent,
            componentName: "Large forgings",
            componentID: "component:large-forgings",
            sourceTitle: "NRC model evidence",
            sourceURL: URL(string: "https://example.invalid/model-nrc"),
            publisher: "NRC",
            evidenceType: .regulatoryInspection,
            quote: "Synthetic model evidence row.",
            confidenceScore: 72,
            status: .accepted
        )
        XCTAssertEqual(try database.importAcceptedClaims([draft]), 1)

        let model = AtlasAppModel(database: database)
        model.start()
        model.selectNode(id: "company:atlas-forge-works")

        XCTAssertEqual(model.selectedEntityEvidenceDetails.first?.source.title, "NRC model evidence")
    }
}
