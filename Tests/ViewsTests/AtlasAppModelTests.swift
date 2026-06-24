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

    func testTickerSecuritySelectionResolvesIssuerSummary() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        model.selectNode(id: "security:bwxt-listed-security")

        let security = try XCTUnwrap(model.selectedEntity)
        XCTAssertEqual(security.ticker, "BWXT")
        let issuer = try XCTUnwrap(model.issuerSummary(for: security))
        XCTAssertEqual(issuer.targetID, "company:bwx-technologies-inc")
        XCTAssertEqual(issuer.targetLabel, "BWX Technologies, Inc.")
        XCTAssertGreaterThanOrEqual(issuer.confidenceScore, 70)
        XCTAssertGreaterThanOrEqual(issuer.evidenceCount, 1)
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

    func testPathfinderLoadsSourceTrailForPathEdges() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        model.pathStartID = "company:doosan-enerbility"
        model.pathEndID = "reactor_design:ap1000"
        model.findPath()

        let path = try XCTUnwrap(model.pathResults.first)
        XCTAssertFalse(path.edgeIDs.isEmpty)
        for edgeID in path.edgeIDs {
            let summary = try XCTUnwrap(model.pathEvidenceSummaries[edgeID])
            XCTAssertEqual(summary.relationship.id, edgeID)
            XCTAssertFalse(summary.label.isEmpty)
            XCTAssertFalse(summary.evidenceDetails.isEmpty)
            XCTAssertFalse(summary.evidenceDetails.first?.source.title.isEmpty ?? true)
        }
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

    func testPathfinderPickerOptionsAreCappedAndPreserveSelection() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        XCTAssertGreaterThan(model.filteredPathStartOptions.count, model.visiblePathStartOptions.count)
        XCTAssertLessThanOrEqual(model.visiblePathStartOptions.count, 121)
        XCTAssertGreaterThan(model.filteredPathTargetOptions.count, model.visiblePathTargetOptions.count)
        XCTAssertLessThanOrEqual(model.visiblePathTargetOptions.count, 121)

        let selectedStart = try XCTUnwrap(model.filteredPathStartOptions.last)
        model.pathStartID = selectedStart.id
        XCTAssertTrue(model.visiblePathStartOptions.contains { $0.id == selectedStart.id })
        XCTAssertLessThanOrEqual(model.visiblePathStartOptions.count, 121)

        let selectedTarget = try XCTUnwrap(model.filteredPathTargetOptions.last)
        model.pathEndID = selectedTarget.id
        XCTAssertTrue(model.visiblePathTargetOptions.contains { $0.id == selectedTarget.id })
        XCTAssertLessThanOrEqual(model.visiblePathTargetOptions.count, 121)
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
        XCTAssertGreaterThanOrEqual(model.coverageStats.marketLinkedCompanyCount, 155)
        XCTAssertEqual(model.publicEquityCandidates.map(\.researchScore), model.publicEquityCandidates.map(\.researchScore).sorted(by: >))
        XCTAssertFalse(model.componentBottlenecks.isEmpty)
        XCTAssertFalse(model.countryExposures.isEmpty)
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:northstar-utility" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:aecon" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:deep-fission" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:asp-isotopes-inc" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:korea-electric-power-corp" })
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:x-energy-inc" })

        model.exportPublicIssuerResearchList()
        XCTAssertEqual(model.exportedURLs.count, 2)
        for url in model.exportedURLs {
            XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        }
        defer {
            for url in model.exportedURLs {
                try? FileManager.default.removeItem(at: url)
            }
        }
        let csvURL = try XCTUnwrap(model.exportedURLs.first { $0.pathExtension == "csv" })
        let markdownURL = try XCTUnwrap(model.exportedURLs.first { $0.pathExtension == "md" })
        let csv = try String(contentsOf: csvURL, encoding: .utf8)
        let markdown = try String(contentsOf: markdownURL, encoding: .utf8)
        XCTAssertTrue(csv.contains("rank,company,ticker,exchange"))
        XCTAssertTrue(csv.contains("X-Energy, Inc."))
        XCTAssertTrue(csv.contains(",XE,Nasdaq,"))
        XCTAssertTrue(markdown.contains("# Public Issuer Research List"))
        XCTAssertTrue(markdown.contains("X-Energy, Inc."))
        XCTAssertTrue(markdown.contains("not an investment recommendation"))

        model.publicEquityMinimumMarketCapMillions = "2,000"
        model.applyPublicEquityFilters()

        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertFalse(model.publicEquityCandidates.contains { $0.entity.id == "company:northstar-utility" })

        let context = try XCTUnwrap(model.watchlistContext["company:atlas-forge-works"])
        XCTAssertTrue(context.keyComponents.contains { $0.contains("Large forgings") })
        XCTAssertFalse(context.recentEvidence.isEmpty)

        model.publicEquityComponentQuery = "forgings"
        model.applyPublicEquityFilters()
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertFalse(model.publicEquityCandidates.contains { $0.entity.id == "company:northstar-utility" })

        model.publicEquityMinimumMarketCapMillions = ""
        model.applyPublicEquityComponentFilter("carbon seamless")
        XCTAssertTrue(model.publicEquityCandidates.contains { $0.entity.id == "company:bwx-technologies-inc" })
        XCTAssertFalse(model.publicEquityCandidates.contains { $0.entity.id == "company:atlas-forge-works" })

        model.applyPublicEquityComponentFilter("")
        model.publicEquityMinimumMarketCapMillions = "2,000"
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

        let bottleneck = try XCTUnwrap(model.componentBottlenecks.first { $0.publicCompanyCount > 0 })
        model.focusComponentBottleneck(bottleneck)
        XCTAssertEqual(model.filters.componentIDs, [bottleneck.component.id])
        XCTAssertEqual(model.publicEquityComponentQuery, bottleneck.component.name)
        XCTAssertEqual(model.selectedSection, .graph)
        XCTAssertFalse(model.graph.edges.isEmpty)
        XCTAssertTrue(model.graph.edges.allSatisfy { $0.targetID == bottleneck.component.id })

        model.researchPublicExposure(bottleneck)
        XCTAssertEqual(model.publicEquityComponentQuery, bottleneck.component.name)
        XCTAssertEqual(model.selectedSection, .home)

        let country = try XCTUnwrap(model.countryExposures.first { $0.supplierCount > 0 })
        model.focusCountryExposure(country)
        XCTAssertEqual(model.filters.countryCodes, [country.countryCode])
        XCTAssertEqual(model.selectedSection, .graph)
        XCTAssertFalse(model.graph.edges.isEmpty)
        let graphCompanyIDs = Set(model.graph.nodes.filter { $0.countryCode == country.countryCode }.map(\.id))
        XCTAssertFalse(graphCompanyIDs.isEmpty)
    }

    func testImportFileLoadsLocalHTMLSourceDraft() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        let html = """
        <html>
          <head>
            <title>GE Vernova | public project source</title>
            <meta property="og:site_name" content="Project Publisher">
            <link rel="canonical" href="https://example.invalid/ge-vernova-project">
          </head>
          <body>GE Vernova is mentioned in this saved public source.</body>
        </html>
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).html")
        try html.write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }

        model.importFile(url: url)

        XCTAssertEqual(model.reviewQueue.job?.sourceKind, .localFile)
        let draft = try XCTUnwrap(model.reviewQueue.drafts.first)
        XCTAssertEqual(draft.subjectEntityType, .sourceDocument)
        XCTAssertEqual(draft.predicate, .mentions)
        XCTAssertEqual(draft.objectName, "GE Vernova")
        XCTAssertEqual(draft.publisher, "Project Publisher")
        XCTAssertEqual(draft.validationErrors, [])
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

    func testSelectedCompanyResearchCardExportWritesEvidenceBackedMarkdown() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()
        model.selectNode(id: "company:atlas-forge-works")

        model.exportSelectedCompanyResearchCard()

        let url = try XCTUnwrap(model.exportedURLs.first)
        defer { try? FileManager.default.removeItem(at: url) }
        let markdown = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(markdown.contains("# Atlas Forge Works"))
        XCTAssertTrue(markdown.contains("Large forgings"))
        XCTAssertTrue(markdown.contains("Synthetic demo data"))
        XCTAssertTrue(markdown.contains("not an investment recommendation"))
    }

    func testSelectedRelationshipEvidenceCardExportWritesSourceTrail() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()
        model.selectEdge(id: "rel:demo:atlas-forge-large-forgings")

        model.exportSelectedRelationshipEvidenceCard()

        let url = try XCTUnwrap(model.exportedURLs.first)
        defer { try? FileManager.default.removeItem(at: url) }
        let markdown = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(markdown.contains("# Atlas Forge Works supplies component Large forgings"))
        XCTAssertTrue(markdown.contains("Confidence: 55"))
        XCTAssertTrue(markdown.contains("Synthetic demo data"))
        XCTAssertTrue(markdown.contains("Evidence note: Synthetic demo claim"))
    }

    func testResearchRadarWatchlistActionsAndBriefExport() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        XCTAssertEqual(model.researchRadar.count, 5)
        XCTAssertTrue(model.researchRadar.contains { $0.kind == .publicIssuer })
        XCTAssertTrue(model.researchRadar.contains { $0.kind == .bottleneck })
        XCTAssertTrue(model.researchRadar.contains { $0.kind == .region })
        XCTAssertTrue(model.researchRadar.contains { $0.kind == .watchlist })
        XCTAssertTrue(model.researchRadar.contains { $0.kind == .dataQuality })

        XCTAssertTrue(model.watchlistActions.contains { action in
            action.entityID == "company:atlas-forge-works" && action.title == "Answer open question"
        })
        XCTAssertTrue(model.watchlistActions.contains { action in
            action.entityID == "company:atlas-forge-works" && action.title == "Trace component exposure"
        })
        XCTAssertEqual(model.watchlistActions.map(\.priority), model.watchlistActions.map(\.priority).sorted(by: >))

        let watchlistRadar = try XCTUnwrap(model.researchRadar.first { $0.kind == .watchlist })
        model.openRadarItem(watchlistRadar)
        XCTAssertEqual(model.selectedEntity?.id, "company:atlas-forge-works")

        model.exportResearchBrief()

        let url = try XCTUnwrap(model.exportedURLs.first)
        defer { try? FileManager.default.removeItem(at: url) }
        let markdown = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(markdown.contains("# Nuclear Supply Atlas Research Brief"))
        XCTAssertTrue(markdown.contains("## Research Radar"))
        XCTAssertTrue(markdown.contains("## Watchlist Action Queue"))
        XCTAssertTrue(markdown.contains("Atlas Forge Works"))
        XCTAssertTrue(markdown.contains("not an investment recommendation"))
    }

    func testPathEvidenceExportWritesCurrentSourceTrail() throws {
        let database = try AtlasDatabase.inMemory()
        let model = AtlasAppModel(database: database)
        model.start()

        model.pathStartID = "company:doosan-enerbility"
        model.pathEndID = "reactor_design:ap1000"
        model.findPath()
        model.exportCurrentPathEvidence()

        let url = try XCTUnwrap(model.exportedURLs.first)
        defer { try? FileManager.default.removeItem(at: url) }
        let markdown = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(markdown.contains("# Path Evidence Source Trail"))
        XCTAssertTrue(markdown.contains("Doosan Enerbility"))
        XCTAssertTrue(markdown.contains("AP1000"))
        XCTAssertTrue(markdown.contains("Relationship ID:"))
        XCTAssertTrue(markdown.contains("not an investment recommendation"))
    }
}
