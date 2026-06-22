import CoreModels
import GraphStore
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
}
