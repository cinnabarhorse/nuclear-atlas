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
