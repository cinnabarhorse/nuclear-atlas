import CoreModels
import DataSources
import Foundation
import ImportPipeline
import XCTest

final class AdapterTests: XCTestCase {
    func testAutomatedFetchersAreExplicitlyDisabledInV01() async throws {
        try await assertAutomatedFetchingDisabled(NRCVendorInspectionAdapter(), expectedName: "NRC Vendor Inspection Reports")
        try await assertAutomatedFetchingDisabled(SECEdgarAdapter(), expectedName: "SEC EDGAR Company Metadata")
    }

    func testManualAdaptersFetchAndParseLocalCSVClaims() async throws {
        let csv = """
        subject_name,predicate,object_name,component_name,source_title,source_url,publisher,evidence_type,quote,confidence_score
        Manual Supplier,supplies_component,,Large forgings,Manual source,https://example.invalid/manual,Contributor,industry_directory,Manual row.,58
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).csv")
        try csv.write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }

        let asmeDrafts = try await drafts(from: ManualASMEImportAdapter(), localFileURL: url)
        XCTAssertEqual(asmeDrafts.first?.subjectName, "Manual Supplier")
        XCTAssertEqual(asmeDrafts.first?.componentName, "Large forgings")

        let ansDrafts = try await drafts(from: ManualANSImportAdapter(), localFileURL: url)
        XCTAssertEqual(ansDrafts.first?.sourceTitle, "Manual source")
        XCTAssertEqual(ansDrafts.first?.confidenceScore, 58)
    }

    func testNRCVendorInspectionAdapterParsesLocalInspectionCSV() async throws {
        let csv = """
        entity_id,canonical_name,report_name,report_date,accession_number,report_url,scope_summary
        company:thermo-fisher-scientific,Thermo Fisher Scientific,Thermo Fisher Scientific,2023-12-03,ML23331A790,https://www.nrc.gov/docs/ML2333/ML23331A790.pdf,Replacement parts manufacturing plus calibration and repair services
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).csv")
        try csv.write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }

        let documents = try await NRCVendorInspectionAdapter().fetch(configuration: AdapterConfiguration(localFileURL: url))
        let drafts = try NRCVendorInspectionAdapter().parse(documents)

        let draft = try XCTUnwrap(drafts.first)
        XCTAssertEqual(draft.id, "draft:nrc-vendor-inspection:ml23331a790")
        XCTAssertEqual(draft.subjectEntityID, "company:thermo-fisher-scientific")
        XCTAssertEqual(draft.predicate, .inspectedBy)
        XCTAssertEqual(draft.objectName, "U.S. Nuclear Regulatory Commission")
        XCTAssertEqual(draft.evidenceType, .regulatoryInspection)
        XCTAssertEqual(draft.confidenceScore, 72)
    }

    func testManualAdapterRequiresLocalFile() async throws {
        do {
            _ = try await ManualASMEImportAdapter().fetch(configuration: AdapterConfiguration())
            XCTFail("Manual adapter should require a local file")
        } catch AdapterError.localFileRequired {
            return
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    private func assertAutomatedFetchingDisabled<A: DataSourceAdapter>(_ adapter: A, expectedName: String) async throws {
        do {
            _ = try await adapter.fetch(configuration: AdapterConfiguration(requestURL: URL(string: "https://example.invalid")))
            XCTFail("\(adapter.displayName) should not fetch automatically")
        } catch AdapterError.automatedFetchingDisabled(let adapterName) {
            XCTAssertEqual(adapterName, expectedName)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    private func drafts<A: DataSourceAdapter>(from adapter: A, localFileURL: URL) async throws -> [ClaimDraft] {
        let documents = try await adapter.fetch(configuration: AdapterConfiguration(localFileURL: localFileURL))
        return try adapter.parse(documents)
    }
}
