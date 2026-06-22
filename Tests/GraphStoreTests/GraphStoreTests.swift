import CoreModels
import Foundation
import GraphEngine
import GraphStore
import ImportPipeline
import XCTest

final class GraphStoreTests: XCTestCase {
    func testMigrationsSeedDemoAndSearch() throws {
        let database = try AtlasDatabase.inMemory()
        try database.seedDemoIfNeeded()

        let entities = try database.entities()
        XCTAssertGreaterThanOrEqual(entities.count, 5)
        XCTAssertFalse(try database.components().isEmpty)

        let graph = try database.loadGraph()
        XCTAssertGreaterThan(graph.nodes.count, 0)
        XCTAssertGreaterThan(graph.edges.count, 0)

        let search = try database.searchEntities("Forge")
        XCTAssertEqual(search.first?.canonicalName, "Atlas Forge Works")
        XCTAssertTrue(try database.validateEvidenceCoverage().isEmpty)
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
        let atlas = try XCTUnwrap(candidates.first { $0.entity.id == "company:atlas-forge-works" })
        XCTAssertEqual(atlas.entity.ticker, "AFW")
        XCTAssertTrue(atlas.componentNames.contains("Large forgings"))
        XCTAssertGreaterThanOrEqual(atlas.evidenceCount, 1)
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

        let snapshot = try database.loadGraph(filters: GraphFilters(includeInferred: true))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let urls = try database.exportSnapshot(snapshot, to: directory)
        XCTAssertEqual(urls.count, 3)
        for url in urls {
            XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        }
    }
}
