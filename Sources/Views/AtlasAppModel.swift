import CoreModels
import DataSources
import Foundation
import GraphEngine
import GraphStore
import ImportPipeline
import SwiftUI
import UniformTypeIdentifiers
import Utilities

public enum AtlasSection: String, CaseIterable, Identifiable {
    case home
    case companies
    case publicIssuers = "public_issuers"
    case graph
    case components
    case imports
    case watchlist
    case settings

    public var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .companies: "Companies"
        case .publicIssuers: "Public Issuers"
        case .graph: "Graph"
        case .components: "Components"
        case .imports: "Imports"
        case .watchlist: "Watchlist"
        case .settings: "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house"
        case .companies: "building.2"
        case .publicIssuers: "chart.line.uptrend.xyaxis"
        case .graph: "point.3.connected.trianglepath.dotted"
        case .components: "shippingbox"
        case .imports: "tray.and.arrow.down"
        case .watchlist: "bookmark"
        case .settings: "gearshape"
        }
    }
}

public struct PathEndpointOption: Identifiable, Hashable, Sendable {
    public var id: String
    public var label: String
    public var kind: EntityType

    public init(id: String, label: String, kind: EntityType) {
        self.id = id
        self.label = label
        self.kind = kind
    }
}

public struct PathEvidenceSummary: Identifiable, Hashable, Sendable {
    public var id: String { relationship.id }
    public var relationship: Relationship
    public var label: String
    public var evidenceDetails: [EvidenceDetail]

    public init(relationship: Relationship, label: String, evidenceDetails: [EvidenceDetail]) {
        self.relationship = relationship
        self.label = label
        self.evidenceDetails = evidenceDetails
    }
}

public struct WatchlistResearchContext: Hashable, Sendable {
    public var keyComponents: [String]
    public var recentEvidence: [EvidenceDetail]

    public init(keyComponents: [String] = [], recentEvidence: [EvidenceDetail] = []) {
        self.keyComponents = keyComponents
        self.recentEvidence = recentEvidence
    }
}

private enum AtlasAppModelError: LocalizedError {
    case invalidMarketCap(String)
    case invertedMarketCapRange

    var errorDescription: String? {
        switch self {
        case let .invalidMarketCap(label):
            "Enter a valid non-negative \(label) market cap in millions."
        case .invertedMarketCapRange:
            "Minimum market cap must be less than or equal to maximum market cap."
        }
    }
}

@MainActor
public final class AtlasAppModel: ObservableObject {
    @Published public var selectedSection: AtlasSection = .graph
    @Published public private(set) var graph = GraphSnapshot.empty
    @Published public private(set) var allEntities: [Entity] = []
    @Published public private(set) var coverageStats = AtlasCoverageStats()
    @Published public private(set) var components: [Component] = []
    @Published public private(set) var certifications: [Certification] = []
    @Published public private(set) var searchResults: [Entity] = []
    @Published public private(set) var catalogSearchResults: [AtlasSearchResult] = []
    @Published public private(set) var watchlist: [WatchlistDetail] = []
    @Published public private(set) var watchlistContext: [String: WatchlistResearchContext] = [:]
    @Published public private(set) var selectedEntity: Entity?
    @Published public private(set) var selectedRelationship: Relationship?
    @Published public private(set) var evidenceDetails: [EvidenceDetail] = []
    @Published public private(set) var selectedEntityEvidenceDetails: [EvidenceDetail] = []
    @Published public private(set) var selectedEntityRelationships: [RelationshipSummary] = []
    @Published public private(set) var publicEquityCandidates: [PublicEquityCandidate] = []
    @Published public private(set) var componentBottlenecks: [ComponentBottleneckSummary] = []
    @Published public private(set) var countryExposures: [CountryExposureSummary] = []
    @Published public private(set) var duplicateCandidates: [EntityMergeCandidate] = []
    @Published public var reviewQueue = ImportReviewQueue()
    @Published public var filters = GraphFilters()
    @Published public var searchQuery = ""
    @Published public var publicEquityMinimumMarketCapMillions = ""
    @Published public var publicEquityMaximumMarketCapMillions = ""
    @Published public var publicEquityRequiresQualifiedSource = false
    @Published public var publicEquityComponentQuery = ""
    @Published public var pathStartQuery = ""
    @Published public var pathEndQuery = ""
    @Published public var pathStartID = ""
    @Published public var pathEndID = ""
    @Published public private(set) var pathTargetOptions: [PathEndpointOption] = []
    @Published public private(set) var pathResults: [GraphPath] = []
    @Published public private(set) var pathEvidenceSummaries: [String: PathEvidenceSummary] = [:]
    @Published public private(set) var statusMessage = "Ready"
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var exportedURLs: [URL] = []

    public let database: AtlasDatabase
    private var researchMinimumConfidence: Int?

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public var filteredPathStartOptions: [Entity] {
        Self.filteredEntities(allEntities, query: pathStartQuery)
    }

    public var filteredPathTargetOptions: [PathEndpointOption] {
        Self.filteredEndpointOptions(pathTargetOptions, query: pathEndQuery)
    }

    public var visiblePathStartOptions: [Entity] {
        Self.limitedEntities(filteredPathStartOptions, selectedID: pathStartID)
    }

    public var visiblePathTargetOptions: [PathEndpointOption] {
        Self.limitedEndpointOptions(filteredPathTargetOptions, selectedID: pathEndID)
    }

    public func start() {
        do {
            try database.seedDemoIfNeeded()
            try refreshStaticData()
            try reloadGraph()
            try refreshWatchlist()
            try refreshResearchViews()
            statusMessage = "Loaded graph"
        } catch {
            report(error)
        }
    }

    public func refreshStaticData() throws {
        allEntities = try database.entities()
        coverageStats = try database.coverageStats()
        components = try database.components()
        certifications = try database.certifications()
        searchResults = try database.searchEntities(searchQuery)
        catalogSearchResults = try database.searchCatalog(searchQuery)
        pathTargetOptions = Self.makePathTargetOptions(entities: allEntities, components: components, certifications: certifications)
        if pathStartID.isEmpty {
            pathStartID = allEntities.first?.id ?? ""
        }
        if pathEndID.isEmpty || !pathTargetOptions.contains(where: { $0.id == pathEndID }) {
            pathEndID = pathTargetOptions.dropFirst().first?.id ?? pathTargetOptions.first?.id ?? ""
        }
    }

    public func reloadGraph() throws {
        graph = try database.loadGraph(filters: activeGraphFilters())
    }

    private func reloadGraphIfNeeded() throws {
        let activeFilters = activeGraphFilters()
        guard graph.id != activeFilters.filterHash else { return }
        graph = try database.loadGraph(filters: activeFilters)
    }

    private func activeGraphFilters() -> GraphFilters {
        var activeFilters = filters
        activeFilters.searchQuery = searchQuery
        activeFilters.selectedEntityID = selectedEntity?.id
        return activeFilters
    }

    public func refreshSearchResults() {
        do {
            searchResults = try database.searchEntities(searchQuery)
            catalogSearchResults = try database.searchCatalog(searchQuery)
        } catch {
            report(error)
        }
    }

    public func applyFilters(refreshResearch: Bool = false) {
        do {
            searchResults = try database.searchEntities(searchQuery)
            catalogSearchResults = try database.searchCatalog(searchQuery)
            try reloadGraph()
            if refreshResearch || researchMinimumConfidence != filters.minimumConfidence {
                try refreshResearchViews()
            }
            statusMessage = "\(graph.stats.nodeCount) nodes, \(graph.stats.edgeCount) edges"
        } catch {
            report(error)
        }
    }

    public func applyGraphEdgeLimit(_ edgeLimit: GraphEdgeLimit) {
        guard filters.edgeLimit != edgeLimit else { return }
        filters.edgeLimit = edgeLimit
        do {
            try reloadGraph()
            statusMessage = "\(graph.stats.nodeCount) nodes, \(graph.stats.edgeCount) edges"
        } catch {
            report(error)
        }
    }

    public func openSearchResult(_ result: AtlasSearchResult) {
        if let relationshipID = result.relationshipID {
            selectEdge(id: relationshipID)
            return
        }
        if let entityID = result.entityID {
            selectNode(id: entityID)
            return
        }
        if let componentID = result.componentID {
            filters.componentIDs = [componentID]
            filters.selectedEntityID = nil
            selectedEntity = nil
            selectedRelationship = nil
            evidenceDetails = []
            selectedEntityEvidenceDetails = []
            selectedEntityRelationships = []
            searchQuery = ""
            applyFilters()
            selectedSection = .graph
            return
        }
        if let certificationID = result.certificationID {
            filters.selectedEntityID = nil
            selectedEntity = nil
            selectedRelationship = nil
            evidenceDetails = []
            selectedEntityEvidenceDetails = []
            selectedEntityRelationships = []
            searchQuery = result.title
            applyFilters()
            selectedSection = .graph
            statusMessage = "Showing certification \(certificationID)"
        }
    }

    public func selectNode(id: String) {
        do {
            selectedEntity = try database.entity(id: id)
            filters.selectedEntityID = selectedEntity?.id
            selectedRelationship = nil
            evidenceDetails = []
            selectedEntityEvidenceDetails = try database.entityEvidenceDetails(entityID: id)
            selectedEntityRelationships = try database.relationshipSummaries(entityID: id)
            try reloadGraphIfNeeded()
            selectedSection = .graph
        } catch {
            report(error)
        }
    }

    public func focusNode(id: String) {
        filters.selectedEntityID = id
        selectNode(id: id)
    }

    public func selectEdge(id: String) {
        do {
            filters.selectedEntityID = nil
            selectedRelationship = try database.relationship(id: id)
            selectedEntity = nil
            selectedEntityRelationships = []
            selectedEntityEvidenceDetails = []
            evidenceDetails = try database.evidenceDetails(relationshipID: id)
            try reloadGraphIfNeeded()
            selectedSection = .graph
        } catch {
            report(error)
        }
    }

    public func clearSelection() {
        selectedEntity = nil
        selectedRelationship = nil
        evidenceDetails = []
        selectedEntityEvidenceDetails = []
        selectedEntityRelationships = []
        filters.selectedEntityID = nil
        do {
            try reloadGraphIfNeeded()
            statusMessage = "\(graph.stats.nodeCount) nodes, \(graph.stats.edgeCount) edges"
        } catch {
            report(error)
        }
    }

    public func importFile(url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let data = try Data(contentsOf: url)
            let ext = url.pathExtension.lowercased()
            let drafts: [ClaimDraft]
            let kind: SourceKind
            if ext == "json" {
                drafts = try JSONImporter().importClaims(data: data)
                kind = .json
            } else if ["html", "htm", "pdf", "txt", "text"].contains(ext) {
                let body = String(decoding: data, as: UTF8.self)
                let document = RawSourceDocument(title: url.lastPathComponent, url: url, body: body)
                drafts = try LocalSavedDocumentAdapter().parse([document])
                kind = .localFile
            } else {
                drafts = try CSVImporter().importClaims(data: data, fileName: url.lastPathComponent)
                kind = .csv
            }
            reviewQueue = ImportReviewQueue(
                job: ImportJob(fileName: url.lastPathComponent, sourceKind: kind, summary: "\(drafts.count) drafts"),
                drafts: drafts.map(validate)
            )
            selectedSection = .imports
            statusMessage = "Imported \(drafts.count) draft claims"
        } catch {
            report(error)
        }
    }

    public func loadSampleImport() {
        let sample = """
        subject_name,predicate,object_name,component_name,source_title,source_url,publisher,evidence_type,quote,confidence_score
        Demo Pump Analytics,supplies_component,,Reactor coolant pump,Sample local CSV import,https://example.invalid/local-import,Nuclear Supply Atlas demo dataset,industry_directory,Synthetic CSV import row for review queue testing.,52
        """
        do {
            let drafts = try CSVImporter().importClaims(data: Data(sample.utf8), fileName: "sample-claims.csv")
            reviewQueue = ImportReviewQueue(
                job: ImportJob(fileName: "sample-claims.csv", sourceKind: .csv, summary: "\(drafts.count) drafts"),
                drafts: drafts.map(validate)
            )
            selectedSection = .imports
            statusMessage = "Loaded sample import"
        } catch {
            report(error)
        }
    }

    public func acceptDraft(_ id: ClaimDraft.ID) {
        reviewQueue.accept(id)
    }

    public func rejectDraft(_ id: ClaimDraft.ID) {
        reviewQueue.reject(id)
    }

    public func acceptAllDrafts() {
        reviewQueue.drafts = reviewQueue.drafts.map(validate)
        reviewQueue.acceptAllValid()
    }

    public func commitAcceptedDrafts() {
        do {
            reviewQueue.drafts = reviewQueue.drafts.map(validate)
            let accepted = reviewQueue.acceptedDrafts.filter { $0.validationErrors.isEmpty }
            let count = try database.importAcceptedClaims(accepted)
            reviewQueue = ImportReviewQueue()
            try refreshStaticData()
            try reloadGraph()
            try refreshResearchViews()
            statusMessage = "Committed \(count) accepted claims"
        } catch {
            report(error)
        }
    }

    public func refreshWatchlist() throws {
        let items = try database.watchlist()
        var contexts: [String: WatchlistResearchContext] = [:]
        for detail in items {
            let relationships = try database.relationshipSummaries(entityID: detail.entity.id)
            let components = relationships
                .filter { $0.targetKind == .component }
                .sorted { $0.confidenceScore > $1.confidenceScore }
                .prefix(5)
                .map { "\($0.targetLabel) (\($0.confidenceScore))" }
            contexts[detail.entity.id] = WatchlistResearchContext(
                keyComponents: Array(components),
                recentEvidence: try database.recentEvidence(entityID: detail.entity.id, limit: 3)
            )
        }
        watchlist = items
        watchlistContext = contexts
    }

    public func refreshResearchViews() throws {
        try refreshPublicEquityCandidates()
        componentBottlenecks = try database.componentBottleneckSummaries(minimumConfidence: filters.minimumConfidence)
        countryExposures = try database.countryExposureSummaries(minimumConfidence: filters.minimumConfidence)
        duplicateCandidates = try database.duplicateEntityCandidates()
        researchMinimumConfidence = filters.minimumConfidence
    }

    public func refreshPublicEquityCandidates() throws {
        let bounds = try publicEquityMarketCapBounds()
        publicEquityCandidates = try database.publicEquityCandidates(
            minimumConfidence: filters.minimumConfidence,
            minimumManualMarketCapUSD: bounds.minimum,
            maximumManualMarketCapUSD: bounds.maximum,
            requiresQualifiedSource: publicEquityRequiresQualifiedSource,
            componentQuery: publicEquityComponentQuery
        )
    }

    public func applyPublicEquityFilters() {
        do {
            try refreshPublicEquityCandidates()
            statusMessage = "Updated public equity research list"
        } catch {
            report(error)
        }
    }

    public func applyPublicEquityComponentFilter(_ query: String) {
        publicEquityComponentQuery = query
        applyPublicEquityFilters()
    }

    public func focusComponentBottleneck(_ summary: ComponentBottleneckSummary) {
        filters.componentIDs = [summary.component.id]
        filters.selectedEntityID = nil
        selectedEntity = nil
        selectedRelationship = nil
        evidenceDetails = []
        selectedEntityEvidenceDetails = []
        selectedEntityRelationships = []
        searchQuery = ""
        publicEquityComponentQuery = summary.component.name
        applyFilters()
        selectedSection = .graph
        statusMessage = "Focused \(summary.component.name)"
    }

    public func researchPublicExposure(_ summary: ComponentBottleneckSummary) {
        publicEquityComponentQuery = summary.component.name
        applyPublicEquityFilters()
        selectedSection = .home
    }

    public func focusCountryExposure(_ summary: CountryExposureSummary) {
        filters.countryCodes = [summary.countryCode]
        filters.selectedEntityID = nil
        selectedEntity = nil
        selectedRelationship = nil
        evidenceDetails = []
        selectedEntityEvidenceDetails = []
        selectedEntityRelationships = []
        searchQuery = ""
        applyFilters()
        selectedSection = .graph
        statusMessage = "Focused \(summary.countryCode)"
    }

    public func saveWatchlist(entityID: String, thesisNote: String, openQuestions: String, tags: [String]) {
        do {
            try database.addOrUpdateWatchlist(entityID: entityID, thesisNote: thesisNote, openQuestions: openQuestions, tags: tags)
            try refreshWatchlist()
            statusMessage = "Saved watchlist note"
        } catch {
            report(error)
        }
    }

    public func mergeDuplicate(primaryID: String, duplicateID: String) {
        do {
            try database.mergeEntities(primaryID: primaryID, duplicateID: duplicateID)
            if selectedEntity?.id == duplicateID {
                selectedEntity = try database.entity(id: primaryID)
                selectedEntityRelationships = try database.relationshipSummaries(entityID: primaryID)
            }
            try refreshStaticData()
            try reloadGraph()
            try refreshWatchlist()
            try refreshResearchViews()
            statusMessage = "Merged duplicate entity"
        } catch {
            report(error)
        }
    }

    public func updatePathStartQuerySelection() {
        let options = filteredPathStartOptions
        guard !options.isEmpty, !options.contains(where: { $0.id == pathStartID }) else { return }
        pathStartID = options[0].id
    }

    public func updatePathEndQuerySelection() {
        let options = filteredPathTargetOptions
        guard !options.isEmpty, !options.contains(where: { $0.id == pathEndID }) else { return }
        pathEndID = options[0].id
    }

    public func findPath() {
        guard !pathStartID.isEmpty, !pathEndID.isEmpty else {
            pathResults = []
            pathEvidenceSummaries = [:]
            return
        }
        do {
            let pathFilters = GraphFilters(
                selectedEntityID: pathStartID,
                depth: 6,
                minimumConfidence: filters.minimumConfidence,
                confidenceTiers: filters.confidenceTiers,
                includeInferred: filters.includeInferred,
                predicates: filters.predicates,
                edgeLimit: filters.edgeLimit
            )
            graph = try database.loadGraph(filters: pathFilters)
            searchQuery = ""
            filters.selectedEntityID = pathStartID
            pathResults = PathFinder().findPaths(
                in: graph,
                startID: pathStartID,
                endID: pathEndID,
                minimumConfidence: filters.minimumConfidence,
                allowedPredicates: filters.predicates,
                maxLength: 6
            )
            pathEvidenceSummaries = try loadPathEvidenceSummaries(for: pathResults)
            statusMessage = pathResults.isEmpty ? "No path found across local graph" : "Found \(pathResults.count) path(s) across local graph"
        } catch {
            report(error)
        }
    }

    public func exportCurrentGraph() {
        do {
            let directory = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("NuclearSupplyAtlasExport", isDirectory: true)
            exportedURLs = try database.exportSnapshot(graph, to: directory)
            statusMessage = "Exported selected graph"
        } catch {
            report(error)
        }
    }

    public func exportWatchlistResearchCards() {
        do {
            let directory = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("NuclearSupplyAtlasWatchlistCards", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

            exportedURLs = try watchlist.map { detail in
                let relationships = try database.relationshipSummaries(entityID: detail.entity.id)
                let recentEvidence = try database.recentEvidence(entityID: detail.entity.id, limit: 5)
                let url = directory.appendingPathComponent("\(Self.safeFilename(detail.entity.canonicalName)).md")
                try Self.researchCardMarkdown(
                    entity: detail.entity,
                    thesisNote: detail.item.thesisNote,
                    openQuestions: detail.item.openQuestions,
                    tags: detail.item.userTags,
                    relationships: relationships,
                    recentEvidence: recentEvidence
                )
                    .write(to: url, atomically: true, encoding: .utf8)
                return url
            }
            statusMessage = "Exported \(exportedURLs.count) research card(s)"
        } catch {
            report(error)
        }
    }

    public func exportPublicIssuerResearchList() {
        do {
            let directory = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("NuclearSupplyAtlasPublicIssuers", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

            let csvURL = directory.appendingPathComponent("public-issuer-research-list.csv")
            let markdownURL = directory.appendingPathComponent("public-issuer-research-list.md")
            let filterSummary = publicIssuerFilterSummary()
            try Self.publicIssuerResearchListCSV(candidates: publicEquityCandidates)
                .write(to: csvURL, atomically: true, encoding: .utf8)
            try Self.publicIssuerResearchListMarkdown(candidates: publicEquityCandidates, filterSummary: filterSummary)
                .write(to: markdownURL, atomically: true, encoding: .utf8)

            exportedURLs = [csvURL, markdownURL]
            statusMessage = "Exported \(publicEquityCandidates.count) public issuer candidate(s)"
        } catch {
            report(error)
        }
    }

    public func exportSelectedCompanyResearchCard() {
        guard let entity = selectedEntity else {
            statusMessage = "Select a company before exporting a research card"
            return
        }

        do {
            let directory = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("NuclearSupplyAtlasResearchCards", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

            let watchlistDetail = watchlist.first { $0.entity.id == entity.id }
            let relationships = try database.relationshipSummaries(entityID: entity.id)
            let recentEvidence = try database.recentEvidence(entityID: entity.id, limit: 8)
            let url = directory.appendingPathComponent("\(Self.safeFilename(entity.canonicalName))-research-card.md")
            try Self.researchCardMarkdown(
                entity: entity,
                thesisNote: watchlistDetail?.item.thesisNote,
                openQuestions: watchlistDetail?.item.openQuestions,
                tags: watchlistDetail?.item.userTags ?? [],
                relationships: relationships,
                recentEvidence: recentEvidence
            )
                .write(to: url, atomically: true, encoding: .utf8)

            exportedURLs = [url]
            statusMessage = "Exported research card for \(entity.canonicalName)"
        } catch {
            report(error)
        }
    }

    public func exportSelectedRelationshipEvidenceCard() {
        guard let relationship = selectedRelationship else {
            statusMessage = "Select a relationship before exporting an evidence card"
            return
        }

        do {
            let directory = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("NuclearSupplyAtlasRelationshipCards", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

            let label = relationshipLabel(relationship)
            let details = try database.evidenceDetails(relationshipID: relationship.id)
            let url = directory.appendingPathComponent("\(Self.safeFilename(label))-evidence-card.md")
            try Self.relationshipEvidenceCardMarkdown(relationship: relationship, label: label, evidenceDetails: details)
                .write(to: url, atomically: true, encoding: .utf8)

            exportedURLs = [url]
            statusMessage = "Exported evidence card for selected relationship"
        } catch {
            report(error)
        }
    }

    public func clearError() {
        errorMessage = nil
    }

    public func relationshipLabel(_ relationship: Relationship) -> String {
        let target = relationship.objectEntityID.flatMap { id in
            allEntities.first { $0.id == id }?.canonicalName
        } ?? relationship.objectComponentID.flatMap { id in
            components.first { $0.id == id }?.name
        } ?? relationship.objectCertificationID.flatMap { id in
            certifications.first { $0.id == id }?.name
        } ?? relationship.objectText ?? "Unknown target"
        let subject = allEntities.first(where: { $0.id == relationship.subjectEntityID })?.canonicalName ?? relationship.subjectEntityID
        return "\(subject) \(relationship.predicate.displayName) \(target)"
    }

    public func parentEntity(for entity: Entity) -> Entity? {
        entity.parentEntityID.flatMap { parentID in
            allEntities.first { $0.id == parentID }
        }
    }

    public func issuerSummary(for entity: Entity) -> RelationshipSummary? {
        guard entity.entityType == .security else { return nil }
        return selectedEntityRelationships.first { summary in
            !summary.isOutgoing && summary.targetKind == .company && summary.predicate == .mentions
        }
    }

    public func validationErrors(for draft: ClaimDraft) -> [String] {
        AtlasDatabase.validationErrors(for: draft)
    }

    public func validate(_ draft: ClaimDraft) -> ClaimDraft {
        var copy = draft
        let errors = validationErrors(for: draft)
        copy.validationErrors = errors
        if !errors.isEmpty {
            copy.status = .error
        } else if copy.status == .error {
            copy.status = .pending
        }
        return copy
    }

    private func report(_ error: Error) {
        errorMessage = error.localizedDescription
        statusMessage = "Error"
    }

    private func publicEquityMarketCapBounds() throws -> (minimum: Int?, maximum: Int?) {
        let minimum = try Self.marketCapUSD(fromMillionsText: publicEquityMinimumMarketCapMillions, label: "minimum")
        let maximum = try Self.marketCapUSD(fromMillionsText: publicEquityMaximumMarketCapMillions, label: "maximum")
        if let minimum, let maximum, minimum > maximum {
            throw AtlasAppModelError.invertedMarketCapRange
        }
        return (minimum, maximum)
    }

    private func loadPathEvidenceSummaries(for paths: [GraphPath]) throws -> [String: PathEvidenceSummary] {
        let edgeIDs = Set(paths.flatMap(\.edgeIDs)).sorted()
        var summaries: [String: PathEvidenceSummary] = [:]
        for edgeID in edgeIDs {
            guard let relationship = try database.relationship(id: edgeID) else { continue }
            let details = try database.evidenceDetails(relationshipID: edgeID)
            summaries[edgeID] = PathEvidenceSummary(
                relationship: relationship,
                label: relationshipLabel(relationship),
                evidenceDetails: details
            )
        }
        return summaries
    }

    private func publicIssuerFilterSummary() -> [String] {
        var filters: [String] = []
        if let minimum = Self.nonEmpty(publicEquityMinimumMarketCapMillions) {
            filters.append("Minimum market cap: $\(minimum)M")
        }
        if let maximum = Self.nonEmpty(publicEquityMaximumMarketCapMillions) {
            filters.append("Maximum market cap: $\(maximum)M")
        }
        if let component = Self.nonEmpty(publicEquityComponentQuery) {
            filters.append("Component query: \(component)")
        }
        if publicEquityRequiresQualifiedSource {
            filters.append("Requires regulator/certification/filing source")
        }
        return filters
    }

    private static func marketCapUSD(fromMillionsText text: String, label: String) throws -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "m", with: "", options: .caseInsensitive)
        guard let millions = Double(normalized), millions >= 0 else {
            throw AtlasAppModelError.invalidMarketCap(label)
        }
        return Int(millions * 1_000_000)
    }

    private static func safeFilename(_ value: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_ "))
        let scalars = value.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" }
        return String(scalars).trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: " ", with: "-")
    }

    private static func makePathTargetOptions(entities: [Entity], components: [Component], certifications: [Certification]) -> [PathEndpointOption] {
        let entityOptions = entities.map { entity in
            PathEndpointOption(id: entity.id, label: entity.canonicalName, kind: entity.entityType)
        }
        let componentOptions = components.map { component in
            PathEndpointOption(id: component.id, label: component.name, kind: .component)
        }
        let certificationOptions = certifications.map { certification in
            PathEndpointOption(id: certification.id, label: certification.name, kind: .certification)
        }
        return entityOptions + componentOptions + certificationOptions
    }

    private static func filteredEntities(_ entities: [Entity], query: String) -> [Entity] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedQuery.isEmpty else { return entities }
        return entities.filter { entity in
            matchesPathQuery(normalizedQuery, values: [
                entity.canonicalName,
                entity.id,
                entity.entityType.displayName,
                entity.ticker ?? "",
                entity.exchange ?? "",
                entity.countryCode ?? ""
            ])
        }
    }

    private static let pathPickerOptionLimit = 120

    private static func limitedEntities(_ entities: [Entity], selectedID: String) -> [Entity] {
        guard entities.count > pathPickerOptionLimit else { return entities }
        var visible = Array(entities.prefix(pathPickerOptionLimit))
        if !selectedID.isEmpty,
           !visible.contains(where: { $0.id == selectedID }),
           let selected = entities.first(where: { $0.id == selectedID }) {
            visible.append(selected)
        }
        return visible
    }

    private static func limitedEndpointOptions(_ options: [PathEndpointOption], selectedID: String) -> [PathEndpointOption] {
        guard options.count > pathPickerOptionLimit else { return options }
        var visible = Array(options.prefix(pathPickerOptionLimit))
        if !selectedID.isEmpty,
           !visible.contains(where: { $0.id == selectedID }),
           let selected = options.first(where: { $0.id == selectedID }) {
            visible.append(selected)
        }
        return visible
    }

    private static func filteredEndpointOptions(_ options: [PathEndpointOption], query: String) -> [PathEndpointOption] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedQuery.isEmpty else { return options }
        return options.filter { option in
            matchesPathQuery(normalizedQuery, values: [
                option.label,
                option.id,
                option.kind.displayName
            ])
        }
    }

    private static func matchesPathQuery(_ query: String, values: [String]) -> Bool {
        values.contains { value in
            value.lowercased().contains(query)
        }
    }

    private static func researchCardMarkdown(
        entity: Entity,
        thesisNote: String?,
        openQuestions: String?,
        tags: [String],
        relationships: [RelationshipSummary],
        recentEvidence: [EvidenceDetail]
    ) -> String {
        let components = relationships
            .filter { $0.targetKind == .component }
            .map { "- \($0.targetLabel) (\($0.predicate.displayName), confidence \($0.confidenceScore), evidence rows \($0.evidenceCount))" }
            .joined(separator: "\n")
        let partners = relationships
            .filter { [.company, .subsidiary, .facility, .reactorProject, .reactorDesign].contains($0.targetKind) }
            .map { "- \($0.targetLabel) (\($0.predicate.displayName), confidence \($0.confidenceScore), evidence rows \($0.evidenceCount))" }
            .joined(separator: "\n")
        let evidence = recentEvidence
            .map { "- \($0.source.title) (\($0.source.publisher), trust \($0.source.trustLevel))" }
            .joined(separator: "\n")

        return """
        # \(entity.canonicalName)

        Public status: \(entity.publicStatus.displayName)
        Ticker: \(entity.ticker ?? "None")
        Exchange: \(entity.exchange ?? "None")
        Country: \(entity.countryCode ?? "Unknown")
        Manual market cap: \(AtlasFormatters.marketCap(entity.manualMarketCapUSD))

        ## Why It Matters
        \(nonEmpty(thesisNote) ?? entity.investabilityNote ?? "No thesis note yet.")

        ## Key Components
        \(components.isEmpty ? "No component relationships in the current graph." : components)

        ## Known Partners, Customers, and Projects
        \(partners.isEmpty ? "No partner or project relationships in the current graph." : partners)

        ## Recent Evidence
        \(evidence.isEmpty ? "No evidence rows found for this entity." : evidence)

        ## Open Questions
        \(nonEmpty(openQuestions) ?? entity.openQuestions ?? "No open questions yet.")

        ## Tags
        \(tags.isEmpty ? "None" : tags.joined(separator: ", "))

        This card is a research aid, not an investment recommendation.
        """
    }

    private static func relationshipEvidenceCardMarkdown(
        relationship: Relationship,
        label: String,
        evidenceDetails: [EvidenceDetail]
    ) -> String {
        let evidence = evidenceDetails
            .map { detail in
                var lines = [
                    "- \(detail.source.title)",
                    "  - Publisher: \(detail.source.publisher)",
                    "  - Source type: \(detail.source.sourceType.rawValue)",
                    "  - Evidence type: \(detail.evidence.evidenceType.displayName)",
                    "  - Trust: \(detail.source.trustLevel)",
                    "  - Access date: \(DateParsing.requiredString(detail.source.accessDate))"
                ]
                if let publicationDate = DateParsing.string(detail.source.publicationDate) {
                    lines.append("  - Publication date: \(publicationDate)")
                }
                if let accessionNumber = detail.source.accessionNumber, !accessionNumber.isEmpty {
                    lines.append("  - Accession: \(accessionNumber)")
                }
                if let url = detail.source.url?.absoluteString, !url.isEmpty {
                    lines.append("  - URL: \(url)")
                }
                if let sectionTitle = detail.evidence.sectionTitle, !sectionTitle.isEmpty {
                    lines.append("  - Section: \(sectionTitle)")
                }
                if let pageNumber = detail.evidence.pageNumber {
                    lines.append("  - Page: \(pageNumber)")
                }
                if let quote = detail.evidence.quote, !quote.isEmpty {
                    lines.append("  - Evidence note: \(quote)")
                }
                return lines.joined(separator: "\n")
            }
            .joined(separator: "\n")

        return """
        # \(label)

        Relationship ID: \(relationship.id)
        Predicate: \(relationship.predicate.displayName)
        Scope: \(relationship.relationshipScope ?? "unspecified")
        Confidence: \(relationship.confidenceScore) (\(relationship.confidenceTier.displayName))
        Review status: \(relationship.reviewStatus.rawValue.replacingOccurrences(of: "_", with: " "))
        First seen: \(DateParsing.string(relationship.firstSeenDate) ?? "Unknown")
        Last seen: \(DateParsing.string(relationship.lastSeenDate) ?? "Unknown")

        ## Evidence
        \(evidence.isEmpty ? "No evidence rows found for this relationship." : evidence)

        This card is a source trail, not an investment recommendation.
        """
    }

    private static func publicIssuerResearchListCSV(candidates: [PublicEquityCandidate]) -> String {
        let header = csvRow([
            "rank",
            "company",
            "ticker",
            "exchange",
            "public_status",
            "manual_market_cap_usd",
            "research_score",
            "relationship_count",
            "evidence_count",
            "qualified_source_count",
            "best_source_trust",
            "component_names",
            "ranking_signals",
            "nuclear_exposure_note",
            "investability_note",
            "open_questions"
        ])
        let rows = candidates.enumerated().map { offset, candidate in
            csvRow([
                String(offset + 1),
                candidate.entity.canonicalName,
                candidate.entity.ticker ?? "",
                candidate.entity.exchange ?? "",
                candidate.entity.publicStatus.displayName,
                candidate.entity.manualMarketCapUSD.map(String.init) ?? "",
                String(candidate.researchScore),
                String(candidate.relationshipCount),
                String(candidate.evidenceCount),
                String(candidate.qualifiedSourceCount),
                String(candidate.bestSourceTrust),
                candidate.componentNames.joined(separator: "; "),
                candidate.rankingSignals.joined(separator: "; "),
                candidate.entity.nuclearExposureNote ?? "",
                candidate.entity.investabilityNote ?? "",
                candidate.entity.openQuestions ?? ""
            ])
        }
        return ([header] + rows).joined(separator: "\n") + "\n"
    }

    private static func publicIssuerResearchListMarkdown(candidates: [PublicEquityCandidate], filterSummary: [String]) -> String {
        let filters = filterSummary.isEmpty ? "None" : filterSummary.map { "- \($0)" }.joined(separator: "\n")
        let rows = candidates.enumerated().map { offset, candidate in
            let ticker = [candidate.entity.ticker, candidate.entity.exchange].compactMap(\.self).joined(separator: " · ")
            let components = candidate.componentNames.prefix(8).joined(separator: ", ")
            let signals = candidate.rankingSignals.prefix(5).joined(separator: "; ")
            return """
            \(offset + 1). \(candidate.entity.canonicalName)\(ticker.isEmpty ? "" : " (\(ticker))")
               - Score: \(candidate.researchScore)
               - Source signals: \(candidate.qualifiedSourceCount) qualified, trust \(candidate.bestSourceTrust), \(candidate.evidenceCount) evidence row(s)
               - Components: \(components.isEmpty ? "No component exposure in current filter." : components)
               - Signals: \(signals.isEmpty ? "No ranking signals." : signals)
            """
        }.joined(separator: "\n")

        return """
        # Public Issuer Research List

        Candidates: \(candidates.count)
        Exported: \(DateParsing.requiredString(Date()))

        ## Active Filters
        \(filters)

        ## Candidates
        \(rows.isEmpty ? "No public issuer candidates match the current filters." : rows)

        This list is a research aid, not an investment recommendation.
        """
    }

    private static func csvRow(_ fields: [String]) -> String {
        fields.map { field in
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            if escaped.contains(",") || escaped.contains("\n") || escaped.contains("\"") {
                return "\"\(escaped)\""
            }
            return escaped
        }
        .joined(separator: ",")
    }

    private static func nonEmpty(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed?.isEmpty == false ? trimmed : nil
    }
}
