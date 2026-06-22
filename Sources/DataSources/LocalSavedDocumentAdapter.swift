import CoreModels
import Foundation
import ImportPipeline
import Utilities

public struct LocalSavedDocumentAdapter: DataSourceAdapter {
    public let id = "adapter:local-saved-document"
    public let displayName = "Local Saved HTML/PDF Metadata"
    public let sourceKind: SourceKind = .localFile

    public init() {}

    public func fetch(configuration: AdapterConfiguration) async throws -> [RawSourceDocument] {
        if configuration.requestURL != nil {
            throw AdapterError.automatedFetchingDisabled(adapter: displayName)
        }
        guard let localFileURL = configuration.localFileURL else {
            throw AdapterError.localFileRequired
        }
        let data = try Data(contentsOf: localFileURL)
        let body = String(decoding: data, as: UTF8.self)
        return [RawSourceDocument(title: localFileURL.lastPathComponent, url: localFileURL, body: body)]
    }

    public func parse(_ documents: [RawSourceDocument]) throws -> [ClaimDraft] {
        documents.map(draft(from:))
    }

    public func normalize(_ drafts: [ClaimDraft]) throws -> [NormalizedClaim] {
        drafts.map { ClaimNormalizer().normalize($0) }
    }

    private func draft(from document: RawSourceDocument) -> ClaimDraft {
        let metadata = metadata(from: document)
        let targetName = inferredTargetName(sourceTitle: metadata.title, fileName: document.title)
        let quote = excerpt(in: metadata.searchableText, around: targetName)
            ?? metadata.description
            ?? "Saved source metadata identifies \(metadata.title)."

        return ClaimDraft(
            id: "draft:local-saved-document:\(Slug.stableHex(document.title + metadata.title))",
            subjectName: metadata.title,
            subjectEntityID: Slug.entityID(name: metadata.title, type: .sourceDocument),
            subjectEntityType: .sourceDocument,
            predicate: .mentions,
            objectName: targetName,
            objectEntityID: Slug.entityID(name: targetName, type: .company),
            objectEntityType: .company,
            sourceTitle: metadata.title,
            sourceURL: metadata.publicURL,
            publisher: metadata.publisher,
            evidenceType: metadata.evidenceType,
            quote: quote,
            confidenceScore: metadata.publicURL == nil ? 38 : 45
        )
    }

    private func metadata(from document: RawSourceDocument) -> SavedDocumentMetadata {
        let lowerTitle = document.title.lowercased()
        if lowerTitle.hasSuffix(".pdf") || document.body.contains("%PDF") {
            return pdfMetadata(from: document)
        }
        if document.body.range(of: "<html", options: .caseInsensitive) != nil
            || document.body.range(of: "<meta", options: .caseInsensitive) != nil {
            return htmlMetadata(from: document)
        }
        return plainTextMetadata(from: document)
    }

    private func htmlMetadata(from document: RawSourceDocument) -> SavedDocumentMetadata {
        let meta = htmlMetaValues(in: document.body)
        let linkAttributes = htmlLinkAttributes(in: document.body)
        let title = firstNonEmpty([
            meta["citation_title"],
            meta["dc.title"],
            meta["og:title"],
            meta["twitter:title"],
            htmlTitle(in: document.body),
            fileTitle(document.title)
        ]) ?? fileTitle(document.title)
        let publisher = firstNonEmpty([
            meta["citation_publisher"],
            meta["publisher"],
            meta["og:site_name"],
            meta["dc.publisher"],
            meta["author"]
        ]) ?? "Local saved public document"
        let publicURL = firstNonEmpty([
            linkAttributes["canonical"],
            meta["og:url"],
            meta["twitter:url"],
            meta["citation_public_url"]
        ]).flatMap(URLNormalizer.normalize)
        let visibleText = visibleText(fromHTML: document.body)
        let description = firstNonEmpty([
            meta["description"],
            meta["og:description"],
            meta["twitter:description"]
        ])

        return SavedDocumentMetadata(
            title: title,
            publisher: publisher,
            publicURL: publicURL,
            description: description,
            searchableText: [title, description, visibleText].compactMap(\.self).joined(separator: " "),
            evidenceType: evidenceType(title: title, publisher: publisher, url: publicURL)
        )
    }

    private func pdfMetadata(from document: RawSourceDocument) -> SavedDocumentMetadata {
        let title = firstNonEmpty([
            pdfStringValue("Title", in: document.body),
            fileTitle(document.title)
        ]) ?? fileTitle(document.title)
        let author = pdfStringValue("Author", in: document.body)
        let subject = pdfStringValue("Subject", in: document.body)
        let publisher = firstNonEmpty([author, "Local saved public document"]) ?? "Local saved public document"

        return SavedDocumentMetadata(
            title: title,
            publisher: publisher,
            publicURL: nil,
            description: subject,
            searchableText: [title, author, subject].compactMap(\.self).joined(separator: " "),
            evidenceType: evidenceType(title: title, publisher: publisher, url: nil)
        )
    }

    private func plainTextMetadata(from document: RawSourceDocument) -> SavedDocumentMetadata {
        let firstLine = document.body
            .split(whereSeparator: \.isNewline)
            .map(String.init)
            .first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let title = firstNonEmpty([firstLine, fileTitle(document.title)]) ?? fileTitle(document.title)

        return SavedDocumentMetadata(
            title: title,
            publisher: "Local saved public document",
            publicURL: nil,
            description: nil,
            searchableText: document.body,
            evidenceType: evidenceType(title: title, publisher: "Local saved public document", url: nil)
        )
    }

    private func htmlMetaValues(in html: String) -> [String: String] {
        var values: [String: String] = [:]
        for tag in tags(named: "meta", in: html) {
            let attributes = attributes(in: tag)
            guard let key = firstNonEmpty([attributes["name"], attributes["property"], attributes["itemprop"]])?.lowercased(),
                  let content = attributes["content"],
                  !content.isEmpty else {
                continue
            }
            values[key] = decodeHTMLEntities(content)
        }
        return values
    }

    private func htmlLinkAttributes(in html: String) -> [String: String] {
        var values: [String: String] = [:]
        for tag in tags(named: "link", in: html) {
            let attributes = attributes(in: tag)
            guard let rel = attributes["rel"]?.lowercased(), rel.contains("canonical"),
                  let href = attributes["href"], !href.isEmpty else {
                continue
            }
            values["canonical"] = decodeHTMLEntities(href)
        }
        return values
    }

    private func tags(named name: String, in html: String) -> [String] {
        matches(in: html, pattern: "<\(name)\\b[^>]*>")
    }

    private func attributes(in tag: String) -> [String: String] {
        let pattern = #"([A-Za-z_:.-]+)\s*=\s*["']([^"']*)["']"#
        var values: [String: String] = [:]
        for match in matches(in: tag, pattern: pattern) {
            guard let equalIndex = match.firstIndex(of: "=") else { continue }
            let key = match[..<equalIndex].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let rawValue = match[match.index(after: equalIndex)...].trimmingCharacters(in: .whitespacesAndNewlines)
            values[key] = String(rawValue.dropFirst().dropLast())
        }
        return values
    }

    private func htmlTitle(in html: String) -> String? {
        firstCapture(in: html, pattern: "<title[^>]*>(.*?)</title>").map {
            decodeHTMLEntities(stripTags(fromHTML: $0))
        }
    }

    private func visibleText(fromHTML html: String) -> String {
        let withoutScripts = html
            .replacingOccurrences(of: "(?is)<script\\b.*?</script>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "(?is)<style\\b.*?</style>", with: " ", options: .regularExpression)
        return collapseWhitespace(decodeHTMLEntities(stripTags(fromHTML: withoutScripts)))
    }

    private func stripTags(fromHTML html: String) -> String {
        html.replacingOccurrences(of: "(?is)<[^>]+>", with: " ", options: .regularExpression)
    }

    private func pdfStringValue(_ key: String, in body: String) -> String? {
        firstCapture(in: body, pattern: #"/\#(key)\s*\(([^)]*)\)"#).map(decodePDFString)
    }

    private func inferredTargetName(sourceTitle: String, fileName: String) -> String {
        let separators = [" | ", " - ", ": "]
        var candidate = sourceTitle
        for separator in separators where sourceTitle.contains(separator) {
            candidate = sourceTitle.components(separatedBy: separator).first ?? sourceTitle
            break
        }
        let stripped = candidate
            .replacingOccurrences(of: "(?i)\\b(nrc|vendor|qa|quality assurance|inspection|report|annual|press release|pdf|html|saved source)\\b", with: " ", options: .regularExpression)
        let cleaned = collapseWhitespace(stripped)
        if cleaned.count >= 3 {
            return cleaned
        }
        return fileTitle(fileName)
    }

    private func evidenceType(title: String, publisher: String, url: URL?) -> EvidenceType {
        let haystack = [title, publisher, url?.absoluteString].compactMap(\.self).joined(separator: " ").lowercased()
        if haystack.contains("nuclear regulatory commission") || haystack.contains("nrc.gov") {
            return .regulatoryInspection
        }
        if haystack.contains("10-k") || haystack.contains("annual report") || haystack.contains("sec.gov") {
            return .companyFiling
        }
        if haystack.contains("press release") || haystack.contains("news release") {
            return .pressRelease
        }
        return .genericArticle
    }

    private func excerpt(in text: String, around target: String) -> String? {
        let compact = collapseWhitespace(text)
        guard !compact.isEmpty else { return nil }
        guard let range = compact.range(of: target, options: .caseInsensitive) else {
            return String(compact.prefix(240))
        }
        let lowerBound = compact.index(range.lowerBound, offsetBy: -120, limitedBy: compact.startIndex) ?? compact.startIndex
        let upperBound = compact.index(range.upperBound, offsetBy: 120, limitedBy: compact.endIndex) ?? compact.endIndex
        return String(compact[lowerBound..<upperBound])
    }

    private func matches(in text: String, pattern: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return []
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, range: range).compactMap { match in
            Range(match.range, in: text).map { String(text[$0]) }
        }
    }

    private func firstCapture(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges > 1,
              let captureRange = Range(match.range(at: match.numberOfRanges - 1), in: text) else {
            return nil
        }
        return collapseWhitespace(String(text[captureRange]))
    }

    private func firstNonEmpty(_ values: [String?]) -> String? {
        values.lazy.compactMap { value -> String? in
            let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed?.isEmpty == false ? trimmed : nil
        }.first
    }

    private func fileTitle(_ fileName: String) -> String {
        let base = (fileName as NSString).deletingPathExtension
        return collapseWhitespace(base.replacingOccurrences(of: "[-_]+", with: " ", options: .regularExpression))
    }

    private func collapseWhitespace(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func decodeHTMLEntities(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
    }

    private func decodePDFString(_ value: String) -> String {
        collapseWhitespace(
            value
                .replacingOccurrences(of: "\\(", with: "(")
                .replacingOccurrences(of: "\\)", with: ")")
                .replacingOccurrences(of: "\\\\", with: "\\")
        )
    }
}

private struct SavedDocumentMetadata {
    var title: String
    var publisher: String
    var publicURL: URL?
    var description: String?
    var searchableText: String
    var evidenceType: EvidenceType
}
