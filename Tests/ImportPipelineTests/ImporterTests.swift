import CoreModels
import ImportPipeline
import Utilities
import XCTest

final class ImporterTests: XCTestCase {
    func testCSVParsingCreatesReviewableDraft() throws {
        let csv = """
        subject_name,predicate,object_name,source_title,publisher,evidence_type,quote
        "Alpha Pumps",supplies_to,"Beta Utility","NRC page","NRC",regulatory_inspection,"Named ""relationship"" evidence"
        """
        let drafts = try CSVImporter().importClaims(data: Data(csv.utf8))
        XCTAssertEqual(drafts.count, 1)
        XCTAssertEqual(drafts[0].subjectName, "Alpha Pumps")
        XCTAssertEqual(drafts[0].predicate, .suppliesTo)
        XCTAssertEqual(drafts[0].quote, "Named \"relationship\" evidence")
    }

    func testJSONParsingCreatesDrafts() throws {
        let json = """
        {
          "claims": [
            {
              "id": "draft:json",
              "subjectName": "Gamma Controls",
              "predicate": "supplies_component",
              "componentName": "Instrumentation",
              "sourceTitle": "Local JSON",
              "publisher": "Contributor",
              "evidenceType": "industry_directory",
              "status": "pending",
              "validationErrors": []
            }
          ]
        }
        """
        let drafts = try JSONImporter().importClaims(data: Data(json.utf8))
        XCTAssertEqual(drafts.first?.componentName, "Instrumentation")
    }

    func testEntityResolverHandlesExactAndFuzzyMatches() {
        let resolver = EntityResolver()
        let candidates = [
            Entity(id: "company:alpha-pumps", canonicalName: "Alpha Pumps", entityType: .company),
            Entity(id: "company:beta-utility", canonicalName: "Beta Utility", entityType: .company)
        ]
        XCTAssertEqual(resolver.resolve(name: "Alpha Pumps", candidates: candidates)?.id, "company:alpha-pumps")
        XCTAssertEqual(resolver.resolve(name: "Alpha", candidates: candidates)?.id, "company:alpha-pumps")
    }
}
