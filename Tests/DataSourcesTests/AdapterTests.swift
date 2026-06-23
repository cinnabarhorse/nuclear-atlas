import CoreModels
import DataSources
import Foundation
import ImportPipeline
import XCTest

final class AdapterTests: XCTestCase {
    func testAutomatedFetchersAreExplicitlyDisabled() async throws {
        try await assertAutomatedFetchingDisabled(NRCVendorInspectionAdapter(), expectedName: "NRC Vendor Inspection Reports")
        try await assertAutomatedFetchingDisabled(SECEdgarAdapter(), expectedName: "SEC EDGAR Company Metadata")
        try await assertAutomatedFetchingDisabled(LocalSavedDocumentAdapter(), expectedName: "Local Saved HTML/PDF Metadata")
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

    func testSECEdgarAdapterParsesLocalCompanyTickerJSON() async throws {
        let json = """
        {
          "fields": ["cik", "name", "ticker", "exchange"],
          "data": [
            [1486957, "BWX Technologies, Inc.", "BWXT", "NYSE"],
            [1065059, "CENTRUS ENERGY CORP", "LEU", "NYSE"]
          ]
        }
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).json")
        try json.write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }

        let adapter = SECEdgarAdapter()
        let documents = try await adapter.fetch(configuration: AdapterConfiguration(localFileURL: url))
        let drafts = try adapter.parse(documents)

        XCTAssertEqual(drafts.count, 2)
        let draft = try XCTUnwrap(drafts.first)
        XCTAssertEqual(draft.id, "draft:sec-edgar:1486957:bwxt")
        XCTAssertEqual(draft.subjectEntityID, "company:bwx-technologies-inc")
        XCTAssertEqual(draft.subjectPublicStatus, .public)
        XCTAssertEqual(draft.subjectTicker, "BWXT")
        XCTAssertEqual(draft.subjectExchange, "NYSE")
        XCTAssertEqual(draft.objectEntityID, "security:bwxt-listed-security")
        XCTAssertEqual(draft.objectEntityType, .security)
        XCTAssertEqual(draft.objectTicker, "BWXT")
        XCTAssertEqual(draft.evidenceType, .companyFiling)
        XCTAssertEqual(draft.confidenceScore, 75)

        let normalized = try XCTUnwrap(try adapter.normalize([draft]).first)
        XCTAssertEqual(normalized.subject.publicStatus, .public)
        XCTAssertEqual(normalized.subject.ticker, "BWXT")
        XCTAssertEqual(normalized.objectEntity?.entityType, .security)
        XCTAssertEqual(normalized.objectEntity?.ticker, "BWXT")
        XCTAssertEqual(normalized.source.sourceType, .filing)
        XCTAssertEqual(normalized.relationship.confidenceScore, 75)
    }

    func testLocalSavedDocumentAdapterParsesHTMLMetadata() async throws {
        let html = """
        <!doctype html>
        <html>
          <head>
            <title>BWX Technologies | NRC vendor inspection report</title>
            <meta name="publisher" content="U.S. Nuclear Regulatory Commission">
            <meta name="description" content="BWX Technologies is named in saved NRC inspection metadata.">
            <link rel="canonical" href="https://www.nrc.gov/docs/ML2333/ML23331A790.pdf">
          </head>
          <body>Saved public source text mentions BWX Technologies and nuclear quality assurance inspection scope.</body>
        </html>
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).html")
        try html.write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }

        let adapter = LocalSavedDocumentAdapter()
        let documents = try await adapter.fetch(configuration: AdapterConfiguration(localFileURL: url))
        let drafts = try adapter.parse(documents)

        let draft = try XCTUnwrap(drafts.first)
        XCTAssertEqual(draft.subjectEntityType, .sourceDocument)
        XCTAssertEqual(draft.predicate, .mentions)
        XCTAssertEqual(draft.objectName, "BWX Technologies")
        XCTAssertEqual(draft.objectEntityType, .company)
        XCTAssertEqual(draft.sourceTitle, "BWX Technologies | NRC vendor inspection report")
        XCTAssertEqual(draft.publisher, "U.S. Nuclear Regulatory Commission")
        XCTAssertEqual(draft.sourceURL?.absoluteString, "https://www.nrc.gov/docs/ML2333/ML23331A790.pdf")
        XCTAssertEqual(draft.evidenceType, .regulatoryInspection)
        XCTAssertEqual(draft.confidenceScore, 45)
    }

    func testLocalSavedDocumentAdapterParsesPDFMetadata() async throws {
        let pdf = """
        %PDF-1.7
        1 0 obj
        << /Title (Cameco annual report) /Author (Cameco Corp) /Subject (Fuel cycle disclosure) >>
        endobj
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).pdf")
        try pdf.write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }

        let adapter = LocalSavedDocumentAdapter()
        let documents = try await adapter.fetch(configuration: AdapterConfiguration(localFileURL: url))
        let draft = try XCTUnwrap(try adapter.parse(documents).first)

        XCTAssertEqual(draft.subjectEntityType, .sourceDocument)
        XCTAssertEqual(draft.objectName, "Cameco")
        XCTAssertEqual(draft.publisher, "Cameco Corp")
        XCTAssertEqual(draft.sourceTitle, "Cameco annual report")
        XCTAssertEqual(draft.evidenceType, .companyFiling)
        XCTAssertEqual(draft.confidenceScore, 38)
    }

    func testSourceAdapterRegistryListsPublicSourceAdapters() {
        let ids = Set(SourceAdapterRegistry.adapters.map(\.id))
        XCTAssertTrue(ids.contains("adapter:nrc-vendor-inspection"))
        XCTAssertTrue(ids.contains("adapter:sec-edgar"))
        XCTAssertTrue(ids.contains("adapter:local-saved-document"))

        let localSaved = SourceAdapterRegistry.adapters.first { $0.id == "adapter:local-saved-document" }
        XCTAssertEqual(localSaved?.acceptedExtensions, ["html", "htm", "pdf", "txt"])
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
