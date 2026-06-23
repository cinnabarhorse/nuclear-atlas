import CoreModels
import Foundation
import ImportPipeline
import Utilities

public struct SECEdgarCompanyMetadata: Codable, Hashable, Sendable {
    public var cik: String
    public var name: String
    public var ticker: String?
    public var exchange: String?

    public init(cik: String, name: String, ticker: String? = nil, exchange: String? = nil) {
        self.cik = cik
        self.name = name
        self.ticker = ticker
        self.exchange = exchange
    }
}

public struct SECEdgarAdapter: DataSourceAdapter {
    public let id = "adapter:sec-edgar"
    public let displayName = "SEC EDGAR Company Metadata"
    public let sourceKind: SourceKind = .localFile

    public init() {}

    public func fetch(configuration: AdapterConfiguration) async throws -> [RawSourceDocument] {
        if configuration.requestURL != nil {
            throw AdapterError.automatedFetchingDisabled(adapter: displayName)
        }
        guard let localFileURL = configuration.localFileURL else {
            throw AdapterError.localFileRequired
        }
        let body = try String(contentsOf: localFileURL, encoding: .utf8)
        return [RawSourceDocument(title: localFileURL.lastPathComponent, url: localFileURL, body: body)]
    }

    public func parse(_ documents: [RawSourceDocument]) throws -> [ClaimDraft] {
        try documents.flatMap { document in
            try metadataRows(in: document).map { metadata in
                draft(from: metadata)
            }
        }
    }

    public func normalize(_ drafts: [ClaimDraft]) throws -> [NormalizedClaim] {
        drafts.map { ClaimNormalizer().normalize($0) }
    }

    private func metadataRows(in document: RawSourceDocument) throws -> [SECEdgarCompanyMetadata] {
        guard let data = document.body.data(using: .utf8) else {
            throw AdapterError.unsupportedDocument
        }
        let json = try JSONSerialization.jsonObject(with: data)

        if let payload = json as? [String: Any],
           let fields = payload["fields"] as? [Any],
           let rows = payload["data"] as? [[Any]] {
            return rows.compactMap { row in
                metadata(fromFieldNames: fields, values: row)
            }
        }

        if let rows = json as? [[String: Any]] {
            let metadata = rows.compactMap(metadata(fromObjectRow:))
            if !metadata.isEmpty {
                return metadata
            }
        }

        if let keyedRows = json as? [String: Any] {
            let metadataRows = keyedRows.values.compactMap { value -> SECEdgarCompanyMetadata? in
                guard let row = value as? [String: Any] else { return nil }
                return metadata(fromObjectRow: row)
            }
            if !metadataRows.isEmpty {
                return metadataRows
            }
        }

        throw AdapterError.unsupportedDocument
    }

    private func metadata(fromFieldNames fields: [Any], values: [Any]) -> SECEdgarCompanyMetadata? {
        let fieldNames = fields.compactMap { normalizedKey(stringValue($0)) }
        guard !fieldNames.isEmpty else { return nil }
        var row: [String: String] = [:]
        for (index, value) in values.enumerated() where index < fieldNames.count {
            row[fieldNames[index]] = stringValue(value)
        }
        return metadata(from: row)
    }

    private func metadata(fromObjectRow row: [String: Any]) -> SECEdgarCompanyMetadata? {
        let values = Dictionary(
            uniqueKeysWithValues: row.compactMap { key, value -> (String, String)? in
                guard let normalizedKey = normalizedKey(key),
                      let normalizedValue = stringValue(value) else {
                    return nil
                }
                return (normalizedKey, normalizedValue)
            }
        )
        return metadata(from: values)
    }

    private func metadata(from values: [String: String]) -> SECEdgarCompanyMetadata? {
        guard let cik = firstValue(in: values, keys: ["cik", "cikstr", "cik_str"]),
              let name = firstValue(in: values, keys: ["name", "title", "entityname", "entity_name"]) else {
            return nil
        }
        return SECEdgarCompanyMetadata(
            cik: cik,
            name: name,
            ticker: firstValue(in: values, keys: ["ticker", "symbol"])?.uppercased(),
            exchange: firstValue(in: values, keys: ["exchange", "exchange_name"])
        )
    }

    private func draft(from metadata: SECEdgarCompanyMetadata) -> ClaimDraft {
        let ticker = metadata.ticker
        let exchange = metadata.exchange
        let securityName = ticker.map { "\($0) listed security" } ?? "\(metadata.name) SEC issuer metadata"
        let securityEntityID = ticker
            .map { "security:\(Slug.make($0))-listed-security" }
            ?? Slug.entityID(name: securityName, type: .security)
        let sourceURL = URL(string: "https://www.sec.gov/files/company_tickers_exchange.json")
        let listingText = [ticker, exchange].compactMap { $0 }.joined(separator: " on ")
        let quote = listingText.isEmpty
            ? "SEC company ticker metadata lists \(metadata.name) with CIK \(metadata.cik)."
            : "SEC company_tickers_exchange.json lists \(metadata.name) with ticker \(listingText)."

        return ClaimDraft(
            id: "draft:sec-edgar:\(metadata.cik):\(Slug.make(ticker ?? metadata.name))",
            subjectName: metadata.name,
            subjectEntityID: Slug.entityID(name: metadata.name, type: .company),
            subjectEntityType: .company,
            subjectPublicStatus: .public,
            subjectTicker: ticker,
            subjectExchange: exchange,
            predicate: .mentions,
            objectName: securityName,
            objectEntityID: securityEntityID,
            objectEntityType: .security,
            objectPublicStatus: .public,
            objectTicker: ticker,
            objectExchange: exchange,
            sourceTitle: "SEC EDGAR company_tickers_exchange.json",
            sourceURL: sourceURL,
            publisher: "U.S. Securities and Exchange Commission",
            evidenceType: .companyFiling,
            quote: quote,
            confidenceScore: 75
        )
    }

    private func firstValue(in row: [String: String], keys: [String]) -> String? {
        keys.lazy.compactMap { row[$0] }.first
    }

    private func normalizedKey(_ value: String?) -> String? {
        value?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .filter { $0.isLetter || $0.isNumber || $0 == "_" }
    }

    private func stringValue(_ value: Any?) -> String? {
        guard let value, !(value is NSNull) else { return nil }
        let string: String
        if let value = value as? String {
            string = value
        } else if let value = value as? NSNumber {
            string = value.stringValue
        } else {
            string = String(describing: value)
        }
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
