import CoreModels
import Foundation
import Utilities
import XCTest

final class UtilitiesTests: XCTestCase {
    func testDeterministicIDGenerationDoesNotUseTicker() {
        XCTAssertEqual(Slug.make("Westinghouse Electric Company"), "westinghouse-electric-company")
        XCTAssertEqual(Slug.entityID(name: "BWX Technologies", type: .company), "company:bwx-technologies")
        XCTAssertNotEqual(Slug.entityID(name: "BWX Technologies", type: .company), "company:bwxt")
        XCTAssertEqual(Slug.stableHex("same"), Slug.stableHex("same"))
    }

    func testURLNormalization() {
        let normalized = URLNormalizer.normalize("HTTPS://Example.COM/path/?utm_source=x&b=2#frag")
        XCTAssertEqual(normalized?.absoluteString, "https://example.com/path?b=2")
        XCTAssertEqual(URLNormalizer.normalize("example.com/")?.absoluteString, "https://example.com")
    }

    func testDateParsingUsesStableUTCDayStrings() throws {
        let day = try XCTUnwrap(DateParsing.parse("2026-06-22"))
        XCTAssertEqual(DateParsing.requiredString(day), "2026-06-22")
        XCTAssertEqual(DateParsing.string(day), "2026-06-22")

        let timestamp = try XCTUnwrap(DateParsing.parse("2026-06-22T13:14:15Z"))
        XCTAssertEqual(DateParsing.requiredString(timestamp), "2026-06-22")
    }

    func testOpenNuclearSupplySchemaCoversDataPackageAndInvestorFields() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let url = root.appendingPathComponent("data/schemas/open-nuclear-supply-v0.schema.json")
        let data = try Data(contentsOf: url)
        let schema = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let properties = try XCTUnwrap(schema["properties"] as? [String: Any])

        for key in ["claims", "entities", "relationships", "evidence", "sources", "components", "certifications"] {
            XCTAssertNotNil(properties[key], "Missing root schema property \(key)")
        }

        let defs = try XCTUnwrap(schema["$defs"] as? [String: Any])
        let predicate = try XCTUnwrap(defs["predicate"] as? [String: Any])
        let predicateValues = try XCTUnwrap(predicate["enum"] as? [String])
        XCTAssertTrue(predicateValues.contains("likely_related_to"))

        let entity = try XCTUnwrap(defs["entity"] as? [String: Any])
        let entityProperties = try XCTUnwrap(entity["properties"] as? [String: Any])
        for key in ["nuclear_exposure_note", "bottleneck_score", "evidence_strength", "component_criticality", "manual_market_cap_usd", "investability_note", "open_questions"] {
            XCTAssertNotNil(entityProperties[key], "Missing entity schema property \(key)")
        }
    }
}
