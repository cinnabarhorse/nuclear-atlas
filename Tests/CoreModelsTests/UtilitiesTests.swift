import CoreModels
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
}
