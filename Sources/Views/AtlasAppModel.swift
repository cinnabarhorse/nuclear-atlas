import CoreModels
import Foundation
import GraphEngine
import GraphStore
import ImportPipeline
import SwiftUI
import UniformTypeIdentifiers

public enum AtlasSection: String, CaseIterable, Identifiable {
    case home
    case graph
    case components
    case imports
    case watchlist
    case settings

    public var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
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
        case .graph: "point.3.connected.trianglepath.dotted"
        case .components: "shippingbox"
        case .imports: "tray.and.arrow.down"
        case .watchlist: "bookmark"
        case .settings: "gearshape"
        }
    }
}

@MainActor
public final class AtlasAppModel: ObservableObject {
    @Published public var selectedSection: AtlasSection = .graph
    @Published public private(set) var graph = GraphSnapshot.empty
    @Published public private(set) var allEntities: [Entity] = []
    @Published public private(set) var components: [Component] = []
    @Published public private(set) var certifications: [Certification] = []
    @Published public private(set) var searchResults: [Entity] = []
    @Published public private(set) var watchlist: [WatchlistDetail] = []
    @Published public private(set) var selectedEntity: Entity?
    @Published public private(set) var selectedRelationship: Relationship?
    @Published public private(set) var evidenceDetails: [EvidenceDetail] = []
    @Published public var reviewQueue = ImportReviewQueue()
    @Published public var filters = GraphFilters()
    @Published public var searchQuery = ""
    @Published public var pathStartID = ""
    @Published public var pathEndID = ""
    @Published public private(set) var pathResults: [GraphPath] = []
    @Published public private(set) var statusMessage = "Ready"
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var exportedURLs: [URL] = []

    public let database: AtlasDatabase

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public func start() {
        do {
            try database.seedDemoIfNeeded()
            try refreshStaticData()
            try reloadGraph()
            try refreshWatchlist()
            statusMessage = "Loaded demo graph"
        } catch {
            report(error)
        }
    }

    public func refreshStaticData() throws {
        allEntities = try database.entities()
        components = try database.components()
        certifications = try database.certifications()
        searchResults = try database.searchEntities(searchQuery)
        if pathStartID.isEmpty {
            pathStartID = allEntities.first?.id ?? ""
        }
        if pathEndID.isEmpty {
            pathEndID = allEntities.dropFirst().first?.id ?? allEntities.first?.id ?? ""
        }
    }

    public func reloadGraph() throws {
        var activeFilters = filters
        activeFilters.searchQuery = searchQuery
        activeFilters.selectedEntityID = selectedEntity?.id
        graph = try database.loadGraph(filters: activeFilters)
    }

    public func applyFilters() {
        do {
            searchResults = try database.searchEntities(searchQuery)
            try reloadGraph()
            statusMessage = "\(graph.stats.nodeCount) nodes, \(graph.stats.edgeCount) edges"
        } catch {
            report(error)
        }
    }

    public func selectNode(id: String) {
        do {
            selectedEntity = try database.entity(id: id)
            selectedRelationship = nil
            evidenceDetails = []
            try reloadGraph()
            selectedSection = .graph
        } catch {
            report(error)
        }
    }

    public func focusNode(id: String) {
        selectNode(id: id)
        filters.selectedEntityID = id
        applyFilters()
    }

    public func selectEdge(id: String) {
        do {
            selectedRelationship = try database.relationship(id: id)
            selectedEntity = nil
            evidenceDetails = try database.evidenceDetails(relationshipID: id)
            try reloadGraph()
            selectedSection = .graph
        } catch {
            report(error)
        }
    }

    public func clearSelection() {
        selectedEntity = nil
        selectedRelationship = nil
        evidenceDetails = []
        filters.selectedEntityID = nil
        applyFilters()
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
        reviewQueue.acceptAllValid()
    }

    public func commitAcceptedDrafts() {
        do {
            let count = try database.importAcceptedClaims(reviewQueue.acceptedDrafts)
            reviewQueue = ImportReviewQueue()
            try refreshStaticData()
            try reloadGraph()
            statusMessage = "Committed \(count) accepted claims"
        } catch {
            report(error)
        }
    }

    public func refreshWatchlist() throws {
        watchlist = try database.watchlist()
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

    public func findPath() {
        guard !pathStartID.isEmpty, !pathEndID.isEmpty else { return }
        pathResults = PathFinder().findPaths(
            in: graph,
            startID: pathStartID,
            endID: pathEndID,
            minimumConfidence: filters.minimumConfidence,
            allowedPredicates: filters.predicates,
            maxLength: 6
        )
        statusMessage = pathResults.isEmpty ? "No path found in current graph" : "Found \(pathResults.count) path(s)"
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

    public func clearError() {
        errorMessage = nil
    }

    public func relationshipLabel(_ relationship: Relationship) -> String {
        let target = graph.nodes.first { node in
            node.id == relationship.objectEntityID
                || node.id == relationship.objectComponentID
                || node.id == relationship.objectCertificationID
        }?.label ?? relationship.objectText ?? "Unknown target"
        let subject = allEntities.first(where: { $0.id == relationship.subjectEntityID })?.canonicalName ?? relationship.subjectEntityID
        return "\(subject) \(relationship.predicate.displayName) \(target)"
    }

    private func validate(_ draft: ClaimDraft) -> ClaimDraft {
        var copy = draft
        var errors: [String] = []
        if draft.subjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Missing subject")
        }
        if draft.objectName == nil, draft.componentName == nil, draft.certificationName == nil {
            errors.append("Missing object, component, or certification")
        }
        if draft.sourceTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Missing source title")
        }
        if draft.publisher.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Missing publisher")
        }
        copy.validationErrors = errors
        copy.status = errors.isEmpty ? .pending : .error
        return copy
    }

    private func report(_ error: Error) {
        errorMessage = error.localizedDescription
        statusMessage = "Error"
    }
}
