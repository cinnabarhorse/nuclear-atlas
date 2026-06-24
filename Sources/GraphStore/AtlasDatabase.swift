import CoreModels
import Foundation
import GRDB
import GraphEngine
import ImportPipeline
import Scoring
import Utilities

public struct EvidenceDetail: Identifiable, Hashable, Sendable {
    public var id: String { evidence.id }
    public var evidence: Evidence
    public var source: SourceDocument

    public init(evidence: Evidence, source: SourceDocument) {
        self.evidence = evidence
        self.source = source
    }
}

public struct WatchlistDetail: Identifiable, Hashable, Sendable {
    public var id: String { item.id }
    public var item: WatchlistItem
    public var entity: Entity

    public init(item: WatchlistItem, entity: Entity) {
        self.item = item
        self.entity = entity
    }
}

public struct RelationshipSummary: Identifiable, Hashable, Sendable {
    public var id: String
    public var predicate: RelationshipPredicate
    public var targetID: String
    public var targetLabel: String
    public var targetKind: EntityType
    public var confidenceScore: Int
    public var confidenceTier: ConfidenceTier
    public var evidenceCount: Int
    public var bestSourceTrust: Int
    public var isOutgoing: Bool

    public init(
        id: String,
        predicate: RelationshipPredicate,
        targetID: String,
        targetLabel: String,
        targetKind: EntityType,
        confidenceScore: Int,
        confidenceTier: ConfidenceTier,
        evidenceCount: Int,
        bestSourceTrust: Int,
        isOutgoing: Bool
    ) {
        self.id = id
        self.predicate = predicate
        self.targetID = targetID
        self.targetLabel = targetLabel
        self.targetKind = targetKind
        self.confidenceScore = confidenceScore
        self.confidenceTier = confidenceTier
        self.evidenceCount = evidenceCount
        self.bestSourceTrust = bestSourceTrust
        self.isOutgoing = isOutgoing
    }
}

public struct PublicEquityCandidate: Identifiable, Hashable, Sendable {
    public var id: String { entity.id }
    public var entity: Entity
    public var relationshipCount: Int
    public var evidenceCount: Int
    public var bestSourceTrust: Int
    public var qualifiedSourceCount: Int
    public var researchScore: Int
    public var rankingSignals: [String]
    public var componentNames: [String]

    public init(
        entity: Entity,
        relationshipCount: Int,
        evidenceCount: Int,
        bestSourceTrust: Int,
        qualifiedSourceCount: Int,
        researchScore: Int = 0,
        rankingSignals: [String] = [],
        componentNames: [String]
    ) {
        self.entity = entity
        self.relationshipCount = relationshipCount
        self.evidenceCount = evidenceCount
        self.bestSourceTrust = bestSourceTrust
        self.qualifiedSourceCount = qualifiedSourceCount
        self.researchScore = researchScore
        self.rankingSignals = rankingSignals
        self.componentNames = componentNames
    }
}

public struct ComponentBottleneckSummary: Identifiable, Hashable, Sendable {
    public var id: String { component.id }
    public var component: Component
    public var supplierCount: Int
    public var publicCompanyCount: Int
    public var relationshipCount: Int
    public var evidenceCount: Int
    public var qualifiedSourceCount: Int
    public var bestSourceTrust: Int
    public var averageConfidence: Int
    public var criticalityScore: Int
    public var bottleneckScore: Int
    public var topPublicCompanies: [Entity]
    public var signals: [String]

    public init(
        component: Component,
        supplierCount: Int,
        publicCompanyCount: Int,
        relationshipCount: Int,
        evidenceCount: Int,
        qualifiedSourceCount: Int,
        bestSourceTrust: Int,
        averageConfidence: Int,
        criticalityScore: Int,
        bottleneckScore: Int,
        topPublicCompanies: [Entity] = [],
        signals: [String] = []
    ) {
        self.component = component
        self.supplierCount = supplierCount
        self.publicCompanyCount = publicCompanyCount
        self.relationshipCount = relationshipCount
        self.evidenceCount = evidenceCount
        self.qualifiedSourceCount = qualifiedSourceCount
        self.bestSourceTrust = bestSourceTrust
        self.averageConfidence = averageConfidence
        self.criticalityScore = criticalityScore
        self.bottleneckScore = bottleneckScore
        self.topPublicCompanies = topPublicCompanies
        self.signals = signals
    }
}

public struct CountryComponentExposure: Identifiable, Hashable, Sendable {
    public var id: String { "\(countryCode)|\(component.id)" }
    public var countryCode: String
    public var component: Component
    public var supplierCount: Int
    public var publicExposureCount: Int
    public var relationshipCount: Int
    public var evidenceCount: Int
    public var bestSourceTrust: Int
    public var averageConfidence: Int
    public var criticalityScore: Int
    public var bottleneckScore: Int

    public init(
        countryCode: String,
        component: Component,
        supplierCount: Int,
        publicExposureCount: Int,
        relationshipCount: Int,
        evidenceCount: Int,
        bestSourceTrust: Int,
        averageConfidence: Int,
        criticalityScore: Int,
        bottleneckScore: Int
    ) {
        self.countryCode = countryCode
        self.component = component
        self.supplierCount = supplierCount
        self.publicExposureCount = publicExposureCount
        self.relationshipCount = relationshipCount
        self.evidenceCount = evidenceCount
        self.bestSourceTrust = bestSourceTrust
        self.averageConfidence = averageConfidence
        self.criticalityScore = criticalityScore
        self.bottleneckScore = bottleneckScore
    }
}

public struct CountryExposureSummary: Identifiable, Hashable, Sendable {
    public var id: String { countryCode }
    public var countryCode: String
    public var companyCount: Int
    public var supplierCount: Int
    public var publicExposureCount: Int
    public var componentCount: Int
    public var relationshipCount: Int
    public var evidenceCount: Int
    public var qualifiedSourceCount: Int
    public var bestSourceTrust: Int
    public var criticalComponentCount: Int
    public var scarceCriticalComponentCount: Int
    public var exposureScore: Int
    public var topComponents: [CountryComponentExposure]
    public var signals: [String]

    public init(
        countryCode: String,
        companyCount: Int,
        supplierCount: Int,
        publicExposureCount: Int,
        componentCount: Int,
        relationshipCount: Int,
        evidenceCount: Int,
        qualifiedSourceCount: Int,
        bestSourceTrust: Int,
        criticalComponentCount: Int,
        scarceCriticalComponentCount: Int,
        exposureScore: Int,
        topComponents: [CountryComponentExposure] = [],
        signals: [String] = []
    ) {
        self.countryCode = countryCode
        self.companyCount = companyCount
        self.supplierCount = supplierCount
        self.publicExposureCount = publicExposureCount
        self.componentCount = componentCount
        self.relationshipCount = relationshipCount
        self.evidenceCount = evidenceCount
        self.qualifiedSourceCount = qualifiedSourceCount
        self.bestSourceTrust = bestSourceTrust
        self.criticalComponentCount = criticalComponentCount
        self.scarceCriticalComponentCount = scarceCriticalComponentCount
        self.exposureScore = exposureScore
        self.topComponents = topComponents
        self.signals = signals
    }
}

public struct AtlasCoverageStats: Hashable, Sendable {
    public var companyCount: Int
    public var publicCompanyCount: Int
    public var marketLinkedCompanyCount: Int
    public var componentCount: Int
    public var relationshipCount: Int
    public var evidenceCount: Int
    public var sourceCount: Int

    public init(
        companyCount: Int = 0,
        publicCompanyCount: Int = 0,
        marketLinkedCompanyCount: Int = 0,
        componentCount: Int = 0,
        relationshipCount: Int = 0,
        evidenceCount: Int = 0,
        sourceCount: Int = 0
    ) {
        self.companyCount = companyCount
        self.publicCompanyCount = publicCompanyCount
        self.marketLinkedCompanyCount = marketLinkedCompanyCount
        self.componentCount = componentCount
        self.relationshipCount = relationshipCount
        self.evidenceCount = evidenceCount
        self.sourceCount = sourceCount
    }
}

public struct EntityMergeCandidate: Identifiable, Hashable, Sendable {
    public var id: String { "\(primary.id)|\(duplicate.id)" }
    public var primary: Entity
    public var duplicate: Entity
    public var reason: String

    public init(primary: Entity, duplicate: Entity, reason: String) {
        self.primary = primary
        self.duplicate = duplicate
        self.reason = reason
    }
}

public enum AtlasSearchCategory: String, Codable, CaseIterable, Sendable {
    case company
    case project
    case component
    case certification
    case source
    case watchlistNote = "watchlist_note"
    case entity

    public var displayName: String {
        switch self {
        case .company: "Companies"
        case .project: "Projects and Designs"
        case .component: "Components"
        case .certification: "Certifications"
        case .source: "Sources"
        case .watchlistNote: "Watchlist Notes"
        case .entity: "Other Entities"
        }
    }
}

public struct AtlasSearchResult: Identifiable, Hashable, Sendable {
    public var id: String
    public var category: AtlasSearchCategory
    public var title: String
    public var subtitle: String
    public var entityID: String?
    public var componentID: String?
    public var certificationID: String?
    public var relationshipID: String?

    public init(
        id: String,
        category: AtlasSearchCategory,
        title: String,
        subtitle: String = "",
        entityID: String? = nil,
        componentID: String? = nil,
        certificationID: String? = nil,
        relationshipID: String? = nil
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.subtitle = subtitle
        self.entityID = entityID
        self.componentID = componentID
        self.certificationID = certificationID
        self.relationshipID = relationshipID
    }
}

public struct SelectedGraphExportPackage: Codable, Hashable, Sendable {
    public var snapshot: GraphSnapshot
    public var relationships: [Relationship]
    public var evidence: [Evidence]
    public var sources: [SourceDocument]

    public init(snapshot: GraphSnapshot, relationships: [Relationship], evidence: [Evidence], sources: [SourceDocument]) {
        self.snapshot = snapshot
        self.relationships = relationships
        self.evidence = evidence
        self.sources = sources
    }
}

public enum StoreValidationError: Error, LocalizedError, Equatable {
    case relationshipMissingEvidence(String)
    case sourceMissingRequiredField(String)
    case sourceURLNotNormalized(String)
    case entityWebsiteURLNotNormalized(String)
    case certificationURLNotNormalized(String)
    case entityIDNotStable(String)
    case tickerUsedAsEntityID(String)
    case certificationRelationshipMissingCertification(String)
    case componentRelationshipMissingComponent(String)
    case inferredRelationshipConfidenceTooHigh(String)
    case relationshipConfidenceOutOfRange(String)
    case relationshipConfidenceTierMismatch(String)

    public var errorDescription: String? {
        switch self {
        case let .relationshipMissingEvidence(id):
            "Non-demo relationship \(id) has no evidence row."
        case let .sourceMissingRequiredField(id):
            "Source \(id) is missing title, publisher, access date, or source type."
        case let .sourceURLNotNormalized(id):
            "Source \(id) URL is not normalized."
        case let .entityWebsiteURLNotNormalized(id):
            "Entity \(id) website URL is not normalized."
        case let .certificationURLNotNormalized(id):
            "Certification \(id) source URL is not normalized."
        case let .entityIDNotStable(id):
            "Entity \(id) does not use a stable slug based on its canonical name."
        case let .tickerUsedAsEntityID(id):
            "Entity \(id) appears to use a ticker as its entity ID."
        case let .certificationRelationshipMissingCertification(id):
            "Certified-for relationship \(id) does not link to a certification object."
        case let .componentRelationshipMissingComponent(id):
            "Component capability relationship \(id) does not link to a component object."
        case let .inferredRelationshipConfidenceTooHigh(id):
            "Inferred relationship \(id) has a confidence score above the weak-inferred tier."
        case let .relationshipConfidenceOutOfRange(id):
            "Relationship \(id) has a confidence score outside 0...100."
        case let .relationshipConfidenceTierMismatch(id):
            "Relationship \(id) confidence tier does not match its score."
        }
    }
}

public struct InvalidImportDraft: Equatable, Sendable {
    public var id: String
    public var errors: [String]

    public init(id: String, errors: [String]) {
        self.id = id
        self.errors = errors
    }
}

public enum ImportValidationError: Error, LocalizedError, Equatable, Sendable {
    case invalidDrafts([InvalidImportDraft])

    public var errorDescription: String? {
        switch self {
        case let .invalidDrafts(drafts):
            let details = drafts
                .map { "\($0.id): \($0.errors.joined(separator: ", "))" }
                .joined(separator: "; ")
            return "Import contains invalid accepted claim drafts. \(details)"
        }
    }
}

public final class AtlasDatabase: @unchecked Sendable {
    public let dbQueue: DatabaseQueue
    private var layoutCache: [String: [String: GraphPosition]] = [:]

    public init(path: String) throws {
        dbQueue = try DatabaseQueue(path: path)
        try Migrations.makeMigrator().migrate(dbQueue)
    }

    public static func inMemory() throws -> AtlasDatabase {
        try AtlasDatabase(path: ":memory:")
    }

    public static func applicationSupport() throws -> AtlasDatabase {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Nuclear Supply Atlas", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return try AtlasDatabase(path: directory.appendingPathComponent("atlas.sqlite").path)
    }

    public var databasePath: String {
        dbQueue.path
    }

    public func seedDemoIfNeeded() throws {
        let count = try dbQueue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM entities") ?? 0
        }
        let hasDemoSource = try dbQueue.read { db in
            try Bool.fetchOne(
                db,
                sql: "SELECT EXISTS(SELECT 1 FROM sources WHERE id = ?)",
                arguments: ["source:demo:synthetic-not-public-fact"]
            ) ?? false
        }
        let publicSeedRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: ["public_seed"]
            ) ?? 0
        }
        let publicMarketRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [PublicMarketSeedDataset.scope]
            ) ?? 0
        }
        let nrcVendorInspectionRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [NRCVendorInspectionSeedDataset.scope]
            ) ?? 0
        }
        let asmeNuclearCertificateRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [ASMENuclearCertificateSeedDataset.scope]
            ) ?? 0
        }
        let asmeNQA1CertificationRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [ASMENQA1CertificationSeedDataset.scope]
            ) ?? 0
        }
        let reactorProjectRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [ReactorProjectSeedDataset.scope]
            ) ?? 0
        }
        let neiComponentMapRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [NEIComponentMapSeedDataset.scope]
            ) ?? 0
        }
        let iaeaPRISRelationshipCount = try dbQueue.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM relationships WHERE relationship_scope = ?",
                arguments: [IAEAPRISSeedDataset.scope]
            ) ?? 0
        }
        let isFirstSeed = count == 0
        let shouldSeedDemo = isFirstSeed || hasDemoSource
        let shouldSeedPublicDirectory = isFirstSeed || publicSeedRelationshipCount < PublicSeedDataset.minimumRelationshipCount
        let shouldSeedPublicMarket = isFirstSeed || publicMarketRelationshipCount < PublicMarketSeedDataset.minimumRelationshipCount
        let shouldSeedNRCVendorInspections = isFirstSeed || nrcVendorInspectionRelationshipCount < NRCVendorInspectionSeedDataset.minimumRelationshipCount
        let shouldSeedASMENuclearCertificates = isFirstSeed || asmeNuclearCertificateRelationshipCount < ASMENuclearCertificateSeedDataset.minimumRelationshipCount
        let shouldSeedASMENQA1Certification = isFirstSeed || asmeNQA1CertificationRelationshipCount < ASMENQA1CertificationSeedDataset.minimumRelationshipCount
        let shouldSeedReactorProjects = isFirstSeed || reactorProjectRelationshipCount < ReactorProjectSeedDataset.minimumRelationshipCount
        let shouldSeedNEIComponentMap = isFirstSeed || neiComponentMapRelationshipCount < NEIComponentMapSeedDataset.minimumRelationshipCount
        let shouldSeedIAEAPRIS = isFirstSeed || iaeaPRISRelationshipCount < IAEAPRISSeedDataset.minimumRelationshipCount
        guard shouldSeedDemo || shouldSeedPublicDirectory || shouldSeedPublicMarket || shouldSeedNRCVendorInspections || shouldSeedASMENuclearCertificates || shouldSeedASMENQA1Certification || shouldSeedReactorProjects || shouldSeedNEIComponentMap || shouldSeedIAEAPRIS else { return }

        try dbQueue.write { db in
            let demo = shouldSeedDemo ? DemoDataset.make() : nil
            let publicSeed = shouldSeedPublicDirectory ? PublicSeedDataset.make() : nil
            let publicMarketSeed = shouldSeedPublicMarket ? PublicMarketSeedDataset.make() : nil
            let nrcVendorInspectionSeed = shouldSeedNRCVendorInspections ? NRCVendorInspectionSeedDataset.make() : nil
            let asmeNuclearCertificateSeed = shouldSeedASMENuclearCertificates ? ASMENuclearCertificateSeedDataset.make() : nil
            let asmeNQA1CertificationSeed = shouldSeedASMENQA1Certification ? ASMENQA1CertificationSeedDataset.make() : nil
            let reactorProjectSeed = shouldSeedReactorProjects ? ReactorProjectSeedDataset.make() : nil
            let neiComponentMapSeed = shouldSeedNEIComponentMap ? NEIComponentMapSeedDataset.make() : nil
            let iaeaPRISSeed = shouldSeedIAEAPRIS ? IAEAPRISSeedDataset.make() : nil
            if shouldSeedPublicDirectory {
                try Self.clearGeneratedPublicSeed(db)
            }
            if shouldSeedPublicMarket {
                try Self.clearGeneratedPublicMarketSeed(db)
            }
            if shouldSeedNRCVendorInspections {
                try Self.clearGeneratedNRCVendorInspectionSeed(db)
            }
            if shouldSeedASMENuclearCertificates {
                try Self.clearGeneratedASMENuclearCertificateSeed(db)
            }
            if shouldSeedASMENQA1Certification {
                try Self.clearGeneratedASMENQA1CertificationSeed(db)
            }
            if shouldSeedReactorProjects {
                try Self.clearGeneratedReactorProjectSeed(db)
            }
            if shouldSeedNEIComponentMap {
                try Self.clearGeneratedNEIComponentMapSeed(db)
            }
            if shouldSeedIAEAPRIS {
                try Self.clearGeneratedIAEAPRISSeed(db)
            }
            for component in demo?.components ?? [] {
                try Self.insertComponent(component, db: db)
            }
            for component in publicSeed?.components ?? [] {
                try Self.insertComponent(component, db: db)
            }
            for component in neiComponentMapSeed?.components ?? [] {
                try Self.insertComponent(component, db: db)
            }
            for certification in demo?.certifications ?? [] {
                try Self.insertCertification(certification, db: db)
            }
            for certification in asmeNuclearCertificateSeed?.certifications ?? [] {
                try Self.insertCertification(certification, db: db)
            }
            for certification in asmeNQA1CertificationSeed?.certifications ?? [] {
                try Self.insertCertification(certification, db: db)
            }
            for source in demo?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in publicSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in publicMarketSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in nrcVendorInspectionSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in asmeNuclearCertificateSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in asmeNQA1CertificationSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in reactorProjectSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in neiComponentMapSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for source in iaeaPRISSeed?.sources ?? [] {
                try Self.insertSource(source, db: db)
            }
            for entity in demo?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in publicSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in publicMarketSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in nrcVendorInspectionSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in asmeNuclearCertificateSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in asmeNQA1CertificationSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in reactorProjectSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in neiComponentMapSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for entity in iaeaPRISSeed?.entities ?? [] {
                try Self.insertEntity(entity, db: db)
            }
            for relationship in demo?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in publicSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in publicMarketSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in nrcVendorInspectionSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in asmeNuclearCertificateSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in asmeNQA1CertificationSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in reactorProjectSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in neiComponentMapSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for relationship in iaeaPRISSeed?.relationships ?? [] {
                try Self.insertRelationship(relationship, db: db)
            }
            for evidence in demo?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in publicSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in publicMarketSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in nrcVendorInspectionSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in asmeNuclearCertificateSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in asmeNQA1CertificationSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in reactorProjectSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in neiComponentMapSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            for evidence in iaeaPRISSeed?.evidence ?? [] {
                try Self.insertEvidence(evidence, db: db)
            }
            if isFirstSeed {
                for watchlistItem in demo?.watchlist ?? [] {
                    try Self.insertWatchlistItem(watchlistItem, db: db)
                }
            }
            try Self.rebuildSearchIndex(db)
        }
    }

    public func entities() throws -> [Entity] {
        try dbQueue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM entities ORDER BY canonical_name").map(Self.entity(from:))
        }
    }

    public func components() throws -> [Component] {
        try dbQueue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM components ORDER BY name").map(Self.component(from:))
        }
    }

    public func certifications() throws -> [Certification] {
        try dbQueue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM certifications ORDER BY name").map(Self.certification(from:))
        }
    }

    public func entity(id: String) throws -> Entity? {
        try dbQueue.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM entities WHERE id = ?", arguments: [id]).map(Self.entity(from:))
        }
    }

    public func relationship(id: String) throws -> Relationship? {
        try dbQueue.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM relationships WHERE id = ?", arguments: [id]).map(Self.relationship(from:))
        }
    }

    public func evidenceDetails(relationshipID: String) throws -> [EvidenceDetail] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT e.*, s.id AS source_id_alias, s.title, s.source_type, s.publisher, s.author,
                       s.publication_date, s.access_date, s.url, s.accession_number, s.license_note,
                       s.archive_path, s.trust_level
                FROM evidence e
                JOIN sources s ON s.id = e.source_id
                WHERE e.relationship_id = ?
                ORDER BY s.trust_level DESC, e.created_at DESC
                """, arguments: [relationshipID])
            return rows.map { row in
                EvidenceDetail(evidence: Self.evidence(from: row), source: Self.source(fromEvidenceJoin: row))
            }
        }
    }

    public func recentEvidence(entityID: String, limit: Int = 3) throws -> [EvidenceDetail] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT e.*, s.id AS source_id_alias, s.title, s.source_type, s.publisher, s.author,
                       s.publication_date, s.access_date, s.url, s.accession_number, s.license_note,
                       s.archive_path, s.trust_level
                FROM relationships r
                JOIN evidence e ON e.relationship_id = r.id
                JOIN sources s ON s.id = e.source_id
                WHERE r.subject_entity_id = ? OR r.object_entity_id = ?
                ORDER BY COALESCE(s.publication_date, s.access_date) DESC, s.trust_level DESC, e.created_at DESC
                LIMIT ?
                """, arguments: [entityID, entityID, limit])
            return rows.map { row in
                EvidenceDetail(evidence: Self.evidence(from: row), source: Self.source(fromEvidenceJoin: row))
            }
        }
    }

    public func entityEvidenceDetails(entityID: String, limit: Int = 12) throws -> [EvidenceDetail] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT e.*, s.id AS source_id_alias, s.title, s.source_type, s.publisher, s.author,
                       s.publication_date, s.access_date, s.url, s.accession_number, s.license_note,
                       s.archive_path, s.trust_level
                FROM relationships r
                JOIN evidence e ON e.relationship_id = r.id
                JOIN sources s ON s.id = e.source_id
                WHERE r.subject_entity_id = ? OR r.object_entity_id = ?
                ORDER BY s.trust_level DESC, r.confidence_score DESC,
                         COALESCE(s.publication_date, s.access_date) DESC, e.created_at DESC
                LIMIT ?
                """, arguments: [entityID, entityID, limit])
            return rows.map { row in
                EvidenceDetail(evidence: Self.evidence(from: row), source: Self.source(fromEvidenceJoin: row))
            }
        }
    }

    public func relationshipSummaries(entityID: String) throws -> [RelationshipSummary] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT r.*, COUNT(e.id) AS evidence_count, COALESCE(MAX(s.trust_level), 0) AS best_source_trust
                FROM relationships r
                LEFT JOIN evidence e ON e.relationship_id = r.id
                LEFT JOIN sources s ON s.id = e.source_id
                WHERE r.subject_entity_id = ? OR r.object_entity_id = ?
                GROUP BY r.id
                ORDER BY r.confidence_score DESC, best_source_trust DESC
                """, arguments: [entityID, entityID])
            let relationships = rows.map(Self.relationship(from:))

            var entityIDs: Set<String> = [entityID]
            var componentIDs: Set<String> = []
            var certificationIDs: Set<String> = []
            for relationship in relationships {
                if relationship.subjectEntityID == entityID {
                    if let objectEntityID = relationship.objectEntityID {
                        entityIDs.insert(objectEntityID)
                    }
                    if let objectComponentID = relationship.objectComponentID {
                        componentIDs.insert(objectComponentID)
                    }
                    if let objectCertificationID = relationship.objectCertificationID {
                        certificationIDs.insert(objectCertificationID)
                    }
                } else {
                    entityIDs.insert(relationship.subjectEntityID)
                }
            }

            let entities = try Self.fetchEntityDictionary(db: db, ids: entityIDs)
            let components = try Self.fetchComponentDictionary(db: db, ids: componentIDs)
            let certifications = try Self.fetchCertificationDictionary(db: db, ids: certificationIDs)

            return zip(rows, relationships).compactMap { pair in
                let row = pair.0
                let relationship = pair.1
                let outgoing = relationship.subjectEntityID == entityID
                let target = outgoing
                    ? Self.targetSummary(relationship: relationship, entities: entities, components: components, certifications: certifications)
                    : entities[relationship.subjectEntityID].map { ($0.id, $0.canonicalName, $0.entityType) }
                guard let target else { return nil }
                return RelationshipSummary(
                    id: relationship.id,
                    predicate: relationship.predicate,
                    targetID: target.0,
                    targetLabel: target.1,
                    targetKind: target.2,
                    confidenceScore: relationship.confidenceScore,
                    confidenceTier: relationship.confidenceTier,
                    evidenceCount: row["evidence_count"],
                    bestSourceTrust: row["best_source_trust"],
                    isOutgoing: outgoing
                )
            }
        }
    }

    public func publicEquityCandidates(
        minimumConfidence: Int = 50,
        minimumManualMarketCapUSD: Int? = nil,
        maximumManualMarketCapUSD: Int? = nil,
        requiresQualifiedSource: Bool = false,
        componentQuery: String? = nil
    ) throws -> [PublicEquityCandidate] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT e.*,
                       COUNT(DISTINCT r.id) AS relationship_count,
                       COUNT(DISTINCT ev.id) AS evidence_count,
                       COALESCE(MAX(s.trust_level), 0) AS best_source_trust,
                       SUM(CASE
                           WHEN r.relationship_scope != ?
                            AND (
                                s.source_type IN ('regulator', 'standards_body', 'filing')
                                OR ev.evidence_type IN ('regulatory_inspection', 'company_filing', 'certification_record')
                            )
                           THEN 1 ELSE 0
                       END) AS qualified_source_count,
                       GROUP_CONCAT(c.name, char(31)) AS component_names,
                       (
                           SELECT GROUP_CONCAT(exposure_component.name, char(31))
                           FROM relationships exposure
                           JOIN relationships exposure_child_relationship
                             ON exposure_child_relationship.subject_entity_id = exposure.object_entity_id
                           JOIN components exposure_component
                             ON exposure_component.id = exposure_child_relationship.object_component_id
                           WHERE exposure.subject_entity_id = e.id
                             AND exposure.relationship_scope = ?
                             AND exposure.object_entity_id IS NOT NULL
                       ) AS exposure_component_names
                FROM entities e
                JOIN relationships r ON r.subject_entity_id = e.id OR r.object_entity_id = e.id
                LEFT JOIN components c ON c.id = r.object_component_id
                LEFT JOIN evidence ev ON ev.relationship_id = r.id
                LEFT JOIN sources s ON s.id = ev.source_id
                WHERE e.entity_type = 'company' AND e.public_status = 'public' AND r.confidence_score >= ?
                  AND (? IS NULL OR e.manual_market_cap_usd >= ?)
                  AND (? IS NULL OR e.manual_market_cap_usd <= ?)
                GROUP BY e.id
                HAVING evidence_count > 0 AND (? = 0 OR qualified_source_count > 0)
                ORDER BY COALESCE(e.bottleneck_score, 0) DESC,
                         COALESCE(e.evidence_strength, 0) DESC,
                         best_source_trust DESC,
                         relationship_count DESC
                """, arguments: [
                    PublicMarketSeedDataset.scope,
                    PublicMarketSeedDataset.scope,
                    minimumConfidence,
                    minimumManualMarketCapUSD, minimumManualMarketCapUSD,
                    maximumManualMarketCapUSD, maximumManualMarketCapUSD,
                    requiresQualifiedSource ? 1 : 0
                ])

            let componentTokens = Self.componentFilterTokens(componentQuery)
            let candidates = rows.map { row in
                let entity = Self.entity(from: row)
                let relationshipCount: Int = row["relationship_count"]
                let evidenceCount: Int = row["evidence_count"]
                let bestSourceTrust: Int = row["best_source_trust"]
                let qualifiedSourceCount: Int = row["qualified_source_count"]
                let components = (row["component_names"] as String?)
                    .map { names in
                        Array(Set(names.split(separator: "\u{1F}").map(String.init))).sorted()
                    } ?? []
                let exposureComponents = (row["exposure_component_names"] as String?)
                    .map { names in
                        Array(Set(names.split(separator: "\u{1F}").map(String.init))).sorted()
                    } ?? []
                return PublicEquityCandidate(
                    entity: entity,
                    relationshipCount: relationshipCount,
                    evidenceCount: evidenceCount,
                    bestSourceTrust: bestSourceTrust,
                    qualifiedSourceCount: qualifiedSourceCount,
                    researchScore: Self.publicEquityResearchScore(
                        entity: entity,
                        relationshipCount: relationshipCount,
                        evidenceCount: evidenceCount,
                        bestSourceTrust: bestSourceTrust,
                        qualifiedSourceCount: qualifiedSourceCount
                    ),
                    rankingSignals: Self.publicEquityRankingSignals(
                        entity: entity,
                        relationshipCount: relationshipCount,
                        evidenceCount: evidenceCount,
                        bestSourceTrust: bestSourceTrust,
                        qualifiedSourceCount: qualifiedSourceCount
                    ),
                    componentNames: Array(Set(components + exposureComponents)).sorted()
                )
            }
            let filteredCandidates = componentTokens.isEmpty ? candidates : candidates.filter { candidate in
                candidate.componentNames.contains { component in
                    Self.componentName(component, matches: componentTokens)
                }
            }
            return filteredCandidates.sorted { lhs, rhs in
                if lhs.researchScore != rhs.researchScore { return lhs.researchScore > rhs.researchScore }
                if lhs.qualifiedSourceCount != rhs.qualifiedSourceCount { return lhs.qualifiedSourceCount > rhs.qualifiedSourceCount }
                if lhs.evidenceCount != rhs.evidenceCount { return lhs.evidenceCount > rhs.evidenceCount }
                if lhs.bestSourceTrust != rhs.bestSourceTrust { return lhs.bestSourceTrust > rhs.bestSourceTrust }
                return lhs.entity.canonicalName.localizedStandardCompare(rhs.entity.canonicalName) == .orderedAscending
            }
        }
    }

    public func componentBottleneckSummaries(minimumConfidence: Int = 50, limit: Int = 40) throws -> [ComponentBottleneckSummary] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                WITH component_relationships AS (
                    SELECT r.id AS relationship_id,
                           r.object_component_id AS component_id,
                           r.subject_entity_id AS supplier_id,
                           r.confidence_score
                    FROM relationships r
                    JOIN entities supplier ON supplier.id = r.subject_entity_id
                    WHERE r.object_component_id IS NOT NULL
                      AND supplier.entity_type = 'company'
                      AND r.confidence_score >= ?
                      AND COALESCE(r.relationship_scope, '') != 'demo'
                ),
                supplier_stats AS (
                    SELECT component_id,
                           COUNT(DISTINCT supplier_id) AS supplier_count,
                           COUNT(DISTINCT relationship_id) AS relationship_count,
                           CAST(ROUND(AVG(confidence_score)) AS INTEGER) AS average_confidence
                    FROM component_relationships
                    GROUP BY component_id
                ),
                evidence_stats AS (
                    SELECT cr.component_id,
                           COUNT(DISTINCT ev.id) AS evidence_count,
                           COALESCE(MAX(s.trust_level), 0) AS best_source_trust,
                           COUNT(DISTINCT CASE
                               WHEN s.source_type IN ('regulator', 'standards_body', 'filing')
                                OR ev.evidence_type IN ('regulatory_inspection', 'company_filing', 'certification_record')
                               THEN ev.id END
                           ) AS qualified_source_count
                    FROM component_relationships cr
                    LEFT JOIN evidence ev ON ev.relationship_id = cr.relationship_id
                    LEFT JOIN sources s ON s.id = ev.source_id
                    GROUP BY cr.component_id
                ),
                public_exposures AS (
                    SELECT cr.component_id,
                           cr.supplier_id AS entity_id
                    FROM component_relationships cr
                    JOIN entities public_supplier ON public_supplier.id = cr.supplier_id
                    WHERE public_supplier.public_status = 'public'
                    UNION
                    SELECT cr.component_id,
                           exposure.subject_entity_id AS entity_id
                    FROM component_relationships cr
                    JOIN relationships exposure ON exposure.object_entity_id = cr.supplier_id
                    JOIN entities public_entity ON public_entity.id = exposure.subject_entity_id
                    WHERE exposure.relationship_scope = ?
                      AND public_entity.entity_type = 'company'
                      AND public_entity.public_status = 'public'
                ),
                public_stats AS (
                    SELECT component_id,
                           COUNT(DISTINCT entity_id) AS public_company_count
                    FROM public_exposures
                    GROUP BY component_id
                )
                SELECT c.*,
                       ss.supplier_count,
                       COALESCE(ps.public_company_count, 0) AS public_company_count,
                       ss.relationship_count,
                       COALESCE(es.evidence_count, 0) AS evidence_count,
                       COALESCE(es.qualified_source_count, 0) AS qualified_source_count,
                       COALESCE(es.best_source_trust, 0) AS best_source_trust,
                       COALESCE(ss.average_confidence, 0) AS average_confidence
                FROM supplier_stats ss
                JOIN components c ON c.id = ss.component_id
                LEFT JOIN evidence_stats es ON es.component_id = ss.component_id
                LEFT JOIN public_stats ps ON ps.component_id = ss.component_id
                """, arguments: [minimumConfidence, PublicMarketSeedDataset.scope])

            var summaries = rows.map { row in
                let component = Self.component(from: row)
                let supplierCount: Int = row["supplier_count"]
                let publicCompanyCount: Int = row["public_company_count"]
                let relationshipCount: Int = row["relationship_count"]
                let evidenceCount: Int = row["evidence_count"]
                let qualifiedSourceCount: Int = row["qualified_source_count"]
                let bestSourceTrust: Int = row["best_source_trust"]
                let averageConfidence: Int = row["average_confidence"]
                let criticalityScore = Self.componentCriticalityScore(component)
                let evidenceStrength = Self.componentEvidenceStrength(
                    evidenceCount: evidenceCount,
                    qualifiedSourceCount: qualifiedSourceCount,
                    bestSourceTrust: bestSourceTrust,
                    averageConfidence: averageConfidence
                )
                let baseScore = BottleneckScorer().score(
                    componentCriticality: criticalityScore,
                    evidenceStrength: evidenceStrength,
                    supplierCount: supplierCount
                )
                let publicExposureBonus = min(12, publicCompanyCount * 3)
                let bottleneckScore = min(100, baseScore + publicExposureBonus)
                return ComponentBottleneckSummary(
                    component: component,
                    supplierCount: supplierCount,
                    publicCompanyCount: publicCompanyCount,
                    relationshipCount: relationshipCount,
                    evidenceCount: evidenceCount,
                    qualifiedSourceCount: qualifiedSourceCount,
                    bestSourceTrust: bestSourceTrust,
                    averageConfidence: averageConfidence,
                    criticalityScore: criticalityScore,
                    bottleneckScore: bottleneckScore,
                    signals: Self.componentBottleneckSignals(
                        supplierCount: supplierCount,
                        publicCompanyCount: publicCompanyCount,
                        qualifiedSourceCount: qualifiedSourceCount,
                        bestSourceTrust: bestSourceTrust,
                        criticalityScore: criticalityScore
                    )
                )
            }
            summaries.sort { lhs, rhs in
                if lhs.bottleneckScore != rhs.bottleneckScore { return lhs.bottleneckScore > rhs.bottleneckScore }
                if lhs.publicCompanyCount != rhs.publicCompanyCount { return lhs.publicCompanyCount > rhs.publicCompanyCount }
                if lhs.supplierCount != rhs.supplierCount { return lhs.supplierCount < rhs.supplierCount }
                if lhs.bestSourceTrust != rhs.bestSourceTrust { return lhs.bestSourceTrust > rhs.bestSourceTrust }
                return lhs.component.name.localizedStandardCompare(rhs.component.name) == .orderedAscending
            }

            return try summaries.prefix(limit).map { summary in
                var copy = summary
                copy.topPublicCompanies = try Self.topPublicCompanies(
                    forComponentID: summary.component.id,
                    minimumConfidence: minimumConfidence,
                    limit: 4,
                    db: db
                )
                return copy
            }
        }
    }

    private static func topPublicCompanies(forComponentID componentID: String, minimumConfidence: Int, limit: Int, db: Database) throws -> [Entity] {
        let rows = try Row.fetchAll(db, sql: """
            WITH public_entities AS (
                SELECT e.id
                FROM relationships r
                JOIN entities e ON e.id = r.subject_entity_id
                WHERE r.object_component_id = ?
                  AND r.confidence_score >= ?
                  AND e.entity_type = 'company'
                  AND e.public_status = 'public'
                UNION
                SELECT public_entity.id
                FROM relationships exposure
                JOIN entities public_entity ON public_entity.id = exposure.subject_entity_id
                JOIN relationships supplier_relationship ON supplier_relationship.subject_entity_id = exposure.object_entity_id
                WHERE exposure.relationship_scope = ?
                  AND public_entity.entity_type = 'company'
                  AND public_entity.public_status = 'public'
                  AND supplier_relationship.object_component_id = ?
                  AND supplier_relationship.confidence_score >= ?
            )
            SELECT e.*
            FROM public_entities pe
            JOIN entities e ON e.id = pe.id
            ORDER BY COALESCE(e.bottleneck_score, 0) DESC,
                     COALESCE(e.evidence_strength, 0) DESC,
                     e.canonical_name
            LIMIT ?
            """, arguments: [
                componentID,
                minimumConfidence,
                PublicMarketSeedDataset.scope,
                componentID,
                minimumConfidence,
                limit
            ])
        return rows.map(Self.entity(from:))
    }

    private static func componentCriticalityScore(_ component: Component) -> Int {
        let text = [
            component.name,
            component.systemArea,
            component.description
        ]
            .compactMap { $0 }
            .joined(separator: " ")
            .lowercased()

        let weightedTerms: [(term: String, score: Int)] = [
            ("reactor coolant pump", 98),
            ("reactor vessel", 98),
            ("steam generator", 96),
            ("control rod", 95),
            ("pressure vessel", 94),
            ("nuclear fuel", 94),
            ("zirconium", 92),
            ("relief valve", 92),
            ("safety valve", 92),
            ("heavy water", 90),
            ("containment", 88),
            ("large forging", 88),
            ("forging", 86),
            ("heat exchanger", 84),
            ("coolant", 84),
            ("pump", 82),
            ("valve", 80),
            ("radiation", 80),
            ("seismic", 78),
            ("instrumentation", 78),
            ("nondestructive", 76),
            ("detector", 76),
            ("testing", 70),
            ("quality assurance", 70)
        ]
        return weightedTerms
            .filter { text.contains($0.term) }
            .map(\.score)
            .max() ?? 50
    }

    private static func componentEvidenceStrength(
        evidenceCount: Int,
        qualifiedSourceCount: Int,
        bestSourceTrust: Int,
        averageConfidence: Int
    ) -> Int {
        let evidenceDepth = min(20, evidenceCount)
        let qualifiedBonus = qualifiedSourceCount > 0 ? 12 : 0
        let score = Int(Double(averageConfidence) * 0.45 + Double(bestSourceTrust) * 0.35) + evidenceDepth + qualifiedBonus
        return max(0, min(100, score))
    }

    private static func componentBottleneckSignals(
        supplierCount: Int,
        publicCompanyCount: Int,
        qualifiedSourceCount: Int,
        bestSourceTrust: Int,
        criticalityScore: Int
    ) -> [String] {
        var signals: [String] = []
        if supplierCount <= 5 {
            signals.append("scarce supplier set")
        } else if supplierCount <= 15 {
            signals.append("limited supplier set")
        }
        if publicCompanyCount > 0 {
            signals.append("\(publicCompanyCount) public exposure\(publicCompanyCount == 1 ? "" : "s")")
        }
        if qualifiedSourceCount > 0 {
            signals.append("\(qualifiedSourceCount) regulator/cert/filing source\(qualifiedSourceCount == 1 ? "" : "s")")
        }
        if criticalityScore >= 85 {
            signals.append("high criticality terms")
        }
        if bestSourceTrust >= 70 {
            signals.append("high-trust source")
        }
        return signals
    }

    public func countryExposureSummaries(minimumConfidence: Int = 50, limit: Int = 16) throws -> [CountryExposureSummary] {
        try dbQueue.read { db in
            let componentRows = try Row.fetchAll(db, sql: """
                WITH component_relationships AS (
                    SELECT supplier.country_code,
                           r.id AS relationship_id,
                           r.object_component_id AS component_id,
                           r.subject_entity_id AS supplier_id,
                           r.confidence_score
                    FROM relationships r
                    JOIN entities supplier ON supplier.id = r.subject_entity_id
                    WHERE r.object_component_id IS NOT NULL
                      AND supplier.entity_type = 'company'
                      AND supplier.country_code IS NOT NULL
                      AND supplier.country_code != ''
                      AND r.confidence_score >= ?
                      AND COALESCE(r.relationship_scope, '') != 'demo'
                ),
                public_exposures AS (
                    SELECT cr.country_code,
                           cr.component_id,
                           cr.supplier_id AS entity_id
                    FROM component_relationships cr
                    JOIN entities public_supplier ON public_supplier.id = cr.supplier_id
                    WHERE public_supplier.public_status = 'public'
                    UNION
                    SELECT cr.country_code,
                           cr.component_id,
                           exposure.subject_entity_id AS entity_id
                    FROM component_relationships cr
                    JOIN relationships exposure ON exposure.object_entity_id = cr.supplier_id
                    JOIN entities public_entity ON public_entity.id = exposure.subject_entity_id
                    WHERE exposure.relationship_scope = ?
                      AND public_entity.entity_type = 'company'
                      AND public_entity.public_status = 'public'
                )
                SELECT cr.country_code,
                       c.*,
                       COUNT(DISTINCT cr.supplier_id) AS supplier_count,
                       COUNT(DISTINCT pe.entity_id) AS public_exposure_count,
                       COUNT(DISTINCT cr.relationship_id) AS relationship_count,
                       COUNT(DISTINCT ev.id) AS evidence_count,
                       COALESCE(MAX(s.trust_level), 0) AS best_source_trust,
                       COALESCE(CAST(ROUND(AVG(cr.confidence_score)) AS INTEGER), 0) AS average_confidence
                FROM component_relationships cr
                JOIN components c ON c.id = cr.component_id
                LEFT JOIN public_exposures pe ON pe.country_code = cr.country_code AND pe.component_id = cr.component_id
                LEFT JOIN evidence ev ON ev.relationship_id = cr.relationship_id
                LEFT JOIN sources s ON s.id = ev.source_id
                GROUP BY cr.country_code, cr.component_id
                """, arguments: [minimumConfidence, PublicMarketSeedDataset.scope])

            var componentsByCountry: [String: [CountryComponentExposure]] = [:]
            for row in componentRows {
                let countryCode: String = row["country_code"]
                let component = Self.component(from: row)
                let supplierCount: Int = row["supplier_count"]
                let publicExposureCount: Int = row["public_exposure_count"]
                let relationshipCount: Int = row["relationship_count"]
                let evidenceCount: Int = row["evidence_count"]
                let bestSourceTrust: Int = row["best_source_trust"]
                let averageConfidence: Int = row["average_confidence"]
                let criticalityScore = Self.componentCriticalityScore(component)
                let evidenceStrength = Self.componentEvidenceStrength(
                    evidenceCount: evidenceCount,
                    qualifiedSourceCount: 0,
                    bestSourceTrust: bestSourceTrust,
                    averageConfidence: averageConfidence
                )
                let bottleneckScore = min(100, BottleneckScorer().score(
                    componentCriticality: criticalityScore,
                    evidenceStrength: evidenceStrength,
                    supplierCount: supplierCount
                ) + min(10, publicExposureCount * 2))
                componentsByCountry[countryCode, default: []].append(CountryComponentExposure(
                    countryCode: countryCode,
                    component: component,
                    supplierCount: supplierCount,
                    publicExposureCount: publicExposureCount,
                    relationshipCount: relationshipCount,
                    evidenceCount: evidenceCount,
                    bestSourceTrust: bestSourceTrust,
                    averageConfidence: averageConfidence,
                    criticalityScore: criticalityScore,
                    bottleneckScore: bottleneckScore
                ))
            }

            let countryRows = try Row.fetchAll(db, sql: """
                WITH country_companies AS (
                    SELECT country_code,
                           COUNT(DISTINCT id) AS company_count
                    FROM entities
                    WHERE entity_type = 'company'
                      AND country_code IS NOT NULL
                      AND country_code != ''
                    GROUP BY country_code
                ),
                component_relationships AS (
                    SELECT supplier.country_code,
                           r.id AS relationship_id,
                           r.object_component_id AS component_id,
                           r.subject_entity_id AS supplier_id
                    FROM relationships r
                    JOIN entities supplier ON supplier.id = r.subject_entity_id
                    WHERE r.object_component_id IS NOT NULL
                      AND supplier.entity_type = 'company'
                      AND supplier.country_code IS NOT NULL
                      AND supplier.country_code != ''
                      AND r.confidence_score >= ?
                      AND COALESCE(r.relationship_scope, '') != 'demo'
                ),
                public_exposures AS (
                    SELECT cr.country_code,
                           cr.supplier_id AS entity_id
                    FROM component_relationships cr
                    JOIN entities public_supplier ON public_supplier.id = cr.supplier_id
                    WHERE public_supplier.public_status = 'public'
                    UNION
                    SELECT cr.country_code,
                           exposure.subject_entity_id AS entity_id
                    FROM component_relationships cr
                    JOIN relationships exposure ON exposure.object_entity_id = cr.supplier_id
                    JOIN entities public_entity ON public_entity.id = exposure.subject_entity_id
                    WHERE exposure.relationship_scope = ?
                      AND public_entity.entity_type = 'company'
                      AND public_entity.public_status = 'public'
                ),
                relationship_stats AS (
                    SELECT cr.country_code,
                           COUNT(DISTINCT cr.supplier_id) AS supplier_count,
                           COUNT(DISTINCT cr.component_id) AS component_count,
                           COUNT(DISTINCT cr.relationship_id) AS relationship_count,
                           COUNT(DISTINCT ev.id) AS evidence_count,
                           COUNT(DISTINCT CASE
                               WHEN s.source_type IN ('regulator', 'standards_body', 'filing')
                                OR ev.evidence_type IN ('regulatory_inspection', 'company_filing', 'certification_record')
                               THEN ev.id END
                           ) AS qualified_source_count,
                           COALESCE(MAX(s.trust_level), 0) AS best_source_trust
                    FROM component_relationships cr
                    LEFT JOIN evidence ev ON ev.relationship_id = cr.relationship_id
                    LEFT JOIN sources s ON s.id = ev.source_id
                    GROUP BY cr.country_code
                ),
                public_stats AS (
                    SELECT country_code,
                           COUNT(DISTINCT entity_id) AS public_exposure_count
                    FROM public_exposures
                    GROUP BY country_code
                )
                SELECT cc.country_code,
                       cc.company_count,
                       COALESCE(rs.supplier_count, 0) AS supplier_count,
                       COALESCE(ps.public_exposure_count, 0) AS public_exposure_count,
                       COALESCE(rs.component_count, 0) AS component_count,
                       COALESCE(rs.relationship_count, 0) AS relationship_count,
                       COALESCE(rs.evidence_count, 0) AS evidence_count,
                       COALESCE(rs.qualified_source_count, 0) AS qualified_source_count,
                       COALESCE(rs.best_source_trust, 0) AS best_source_trust
                FROM country_companies cc
                JOIN relationship_stats rs ON rs.country_code = cc.country_code
                LEFT JOIN public_stats ps ON ps.country_code = cc.country_code
                WHERE rs.relationship_count > 0
                """, arguments: [minimumConfidence, PublicMarketSeedDataset.scope])

            var summaries = countryRows.map { row in
                let countryCode: String = row["country_code"]
                let topComponents = (componentsByCountry[countryCode] ?? [])
                    .sorted { lhs, rhs in
                        if lhs.bottleneckScore != rhs.bottleneckScore { return lhs.bottleneckScore > rhs.bottleneckScore }
                        if lhs.publicExposureCount != rhs.publicExposureCount { return lhs.publicExposureCount > rhs.publicExposureCount }
                        if lhs.supplierCount != rhs.supplierCount { return lhs.supplierCount < rhs.supplierCount }
                        return lhs.component.name.localizedStandardCompare(rhs.component.name) == .orderedAscending
                    }
                let criticalComponentCount = topComponents.filter { $0.criticalityScore >= 80 }.count
                let scarceCriticalComponentCount = topComponents.filter { $0.criticalityScore >= 80 && $0.supplierCount <= 3 }.count
                let companyCount: Int = row["company_count"]
                let supplierCount: Int = row["supplier_count"]
                let publicExposureCount: Int = row["public_exposure_count"]
                let componentCount: Int = row["component_count"]
                let relationshipCount: Int = row["relationship_count"]
                let evidenceCount: Int = row["evidence_count"]
                let qualifiedSourceCount: Int = row["qualified_source_count"]
                let bestSourceTrust: Int = row["best_source_trust"]
                let exposureScore = Self.countryExposureScore(
                    supplierCount: supplierCount,
                    publicExposureCount: publicExposureCount,
                    componentCount: componentCount,
                    criticalComponentCount: criticalComponentCount,
                    scarceCriticalComponentCount: scarceCriticalComponentCount,
                    evidenceCount: evidenceCount,
                    bestSourceTrust: bestSourceTrust
                )
                return CountryExposureSummary(
                    countryCode: countryCode,
                    companyCount: companyCount,
                    supplierCount: supplierCount,
                    publicExposureCount: publicExposureCount,
                    componentCount: componentCount,
                    relationshipCount: relationshipCount,
                    evidenceCount: evidenceCount,
                    qualifiedSourceCount: qualifiedSourceCount,
                    bestSourceTrust: bestSourceTrust,
                    criticalComponentCount: criticalComponentCount,
                    scarceCriticalComponentCount: scarceCriticalComponentCount,
                    exposureScore: exposureScore,
                    topComponents: Array(topComponents.prefix(4)),
                    signals: Self.countryExposureSignals(
                        supplierCount: supplierCount,
                        publicExposureCount: publicExposureCount,
                        criticalComponentCount: criticalComponentCount,
                        scarceCriticalComponentCount: scarceCriticalComponentCount,
                        qualifiedSourceCount: qualifiedSourceCount,
                        bestSourceTrust: bestSourceTrust
                    )
                )
            }

            summaries.sort { lhs, rhs in
                if lhs.exposureScore != rhs.exposureScore { return lhs.exposureScore > rhs.exposureScore }
                if lhs.scarceCriticalComponentCount != rhs.scarceCriticalComponentCount {
                    return lhs.scarceCriticalComponentCount > rhs.scarceCriticalComponentCount
                }
                if lhs.supplierCount != rhs.supplierCount { return lhs.supplierCount > rhs.supplierCount }
                return lhs.countryCode.localizedStandardCompare(rhs.countryCode) == .orderedAscending
            }
            return Array(summaries.prefix(limit))
        }
    }

    private static func countryExposureScore(
        supplierCount: Int,
        publicExposureCount: Int,
        componentCount: Int,
        criticalComponentCount: Int,
        scarceCriticalComponentCount: Int,
        evidenceCount: Int,
        bestSourceTrust: Int
    ) -> Int {
        let breadth = min(30, supplierCount / 3) + min(20, componentCount / 25)
        let criticality = min(20, criticalComponentCount * 2) + min(15, scarceCriticalComponentCount * 3)
        let investor = min(15, publicExposureCount * 3)
        let evidence = min(10, evidenceCount / 20) + (bestSourceTrust >= 70 ? 5 : 0)
        return min(100, breadth + criticality + investor + evidence)
    }

    private static func countryExposureSignals(
        supplierCount: Int,
        publicExposureCount: Int,
        criticalComponentCount: Int,
        scarceCriticalComponentCount: Int,
        qualifiedSourceCount: Int,
        bestSourceTrust: Int
    ) -> [String] {
        var signals: [String] = []
        if supplierCount >= 50 {
            signals.append("broad supplier base")
        }
        if publicExposureCount > 0 {
            signals.append("\(publicExposureCount) public exposure\(publicExposureCount == 1 ? "" : "s")")
        }
        if scarceCriticalComponentCount > 0 {
            signals.append("\(scarceCriticalComponentCount) scarce critical categor\(scarceCriticalComponentCount == 1 ? "y" : "ies")")
        } else if criticalComponentCount > 0 {
            signals.append("\(criticalComponentCount) critical categor\(criticalComponentCount == 1 ? "y" : "ies")")
        }
        if qualifiedSourceCount > 0 {
            signals.append("\(qualifiedSourceCount) regulator/cert/filing source\(qualifiedSourceCount == 1 ? "" : "s")")
        }
        if bestSourceTrust >= 70 {
            signals.append("high-trust source")
        }
        return signals
    }

    private static func componentFilterTokens(_ query: String?) -> [String] {
        guard let query else { return [] }
        let normalized = normalizedComponentFilterText(query)
        guard !normalized.isEmpty else { return [] }
        if ["i c", "i and c", "ic"].contains(normalized) {
            return ["instrumentation", "control"]
        }
        return normalized
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
            .filter { $0 != "and" }
    }

    private static func componentName(_ name: String, matches queryTokens: [String]) -> Bool {
        let componentTokens = normalizedComponentFilterText(name)
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
        guard !queryTokens.isEmpty, !componentTokens.isEmpty else { return false }
        return queryTokens.allSatisfy { queryToken in
            componentTokens.contains { componentToken in
                componentToken == queryToken || componentToken.hasPrefix(queryToken) || queryToken.hasPrefix(componentToken)
            }
        }
    }

    private static func normalizedComponentFilterText(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(of: "&", with: " and ")
            .unicodeScalars
            .map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
            .reduce(into: "") { $0.append($1) }
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func coverageStats() throws -> AtlasCoverageStats {
        try dbQueue.read { db in
            AtlasCoverageStats(
                companyCount: try Int.fetchOne(
                    db,
                    sql: "SELECT COUNT(*) FROM entities WHERE entity_type = 'company'"
                ) ?? 0,
                publicCompanyCount: try Int.fetchOne(
                    db,
                    sql: "SELECT COUNT(*) FROM entities WHERE entity_type = 'company' AND public_status = 'public'"
                ) ?? 0,
                marketLinkedCompanyCount: try Int.fetchOne(
                    db,
                    sql: """
                        SELECT COUNT(DISTINCT id)
                        FROM (
                            SELECT id
                            FROM entities
                            WHERE entity_type = 'company' AND public_status = 'public'
                            UNION
                            SELECT r.object_entity_id AS id
                            FROM relationships r
                            JOIN entities e ON e.id = r.object_entity_id
                            WHERE r.relationship_scope = ?
                              AND e.entity_type = 'company'
                        )
                        """,
                    arguments: [PublicMarketSeedDataset.scope]
                ) ?? 0,
                componentCount: try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM components") ?? 0,
                relationshipCount: try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM relationships") ?? 0,
                evidenceCount: try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM evidence") ?? 0,
                sourceCount: try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM sources") ?? 0
            )
        }
    }

    public func duplicateEntityCandidates() throws -> [EntityMergeCandidate] {
        let all = try entities()
        var candidates: [EntityMergeCandidate] = []
        for i in all.indices {
            for j in all.indices where j > i {
                let left = all[i]
                let right = all[j]
                guard left.entityType == right.entityType || left.entityType == .company || right.entityType == .company else {
                    continue
                }
                let leftKey = Self.duplicateKey(left.canonicalName)
                let rightKey = Self.duplicateKey(right.canonicalName)
                if leftKey == rightKey {
                    candidates.append(EntityMergeCandidate(primary: left, duplicate: right, reason: "same normalized name"))
                } else if leftKey.count > 6, rightKey.count > 6, (leftKey.contains(rightKey) || rightKey.contains(leftKey)) {
                    candidates.append(EntityMergeCandidate(primary: left, duplicate: right, reason: "similar normalized name"))
                }
            }
        }
        return candidates
    }

    public func mergeEntities(primaryID: String, duplicateID: String) throws {
        guard primaryID != duplicateID else { return }
        try dbQueue.write { db in
            try db.execute(sql: "UPDATE relationships SET subject_entity_id = ? WHERE subject_entity_id = ?", arguments: [primaryID, duplicateID])
            try db.execute(sql: "UPDATE relationships SET object_entity_id = ? WHERE object_entity_id = ?", arguments: [primaryID, duplicateID])
            try db.execute(sql: "UPDATE entity_aliases SET entity_id = ? WHERE entity_id = ?", arguments: [primaryID, duplicateID])
            try db.execute(sql: "UPDATE watchlist_items SET entity_id = ? WHERE entity_id = ?", arguments: [primaryID, duplicateID])
            try db.execute(sql: "UPDATE entities SET parent_entity_id = ? WHERE parent_entity_id = ?", arguments: [primaryID, duplicateID])
            try db.execute(sql: "DELETE FROM entities WHERE id = ?", arguments: [duplicateID])
            try Self.rebuildSearchIndex(db)
        }
    }

    public func searchEntities(_ query: String, limit: Int = 20) throws -> [Entity] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return try dbQueue.read { db in
                try Row.fetchAll(db, sql: "SELECT * FROM entities ORDER BY canonical_name LIMIT ?", arguments: [limit])
                    .map(Self.entity(from:))
            }
        }

        let terms = trimmed
            .split(whereSeparator: \.isWhitespace)
            .map { "\"\($0.replacingOccurrences(of: "\"", with: "\"\""))\"*" }
            .joined(separator: " ")

        return try dbQueue.read { db in
            do {
                let rows = try Row.fetchAll(db, sql: """
                    SELECT entities.*
                    FROM entity_search
                    JOIN entities ON entities.id = entity_search.entity_id
                    WHERE entity_search MATCH ?
                    ORDER BY
                      CASE WHEN UPPER(COALESCE(entities.ticker, '')) = UPPER(?) THEN 0 ELSE 1 END,
                      CASE entities.entity_type
                        WHEN 'company' THEN 0
                        WHEN 'subsidiary' THEN 1
                        WHEN 'security' THEN 2
                        ELSE 3
                    END, rank
                    LIMIT ?
                    """, arguments: [terms, trimmed, limit])
                return rows.map(Self.entity(from:))
            } catch {
                let like = "%\(trimmed)%"
                let rows = try Row.fetchAll(db, sql: """
                    SELECT * FROM entities
                    WHERE canonical_name LIKE ? OR ticker LIKE ? OR description LIKE ?
                    ORDER BY
                      CASE WHEN UPPER(COALESCE(ticker, '')) = UPPER(?) THEN 0 ELSE 1 END,
                      CASE entity_type
                        WHEN 'company' THEN 0
                        WHEN 'subsidiary' THEN 1
                        WHEN 'security' THEN 2
                        ELSE 3
                    END, canonical_name
                    LIMIT ?
                    """, arguments: [like, like, like, trimmed, limit])
                return rows.map(Self.entity(from:))
            }
        }
    }

    public func searchCatalog(_ query: String, limitPerCategory: Int = 5) throws -> [AtlasSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let like = "%\(trimmed)%"

        return try dbQueue.read { db in
            var results: [AtlasSearchResult] = []

            let entityRows = try Row.fetchAll(db, sql: """
                SELECT * FROM entities
                WHERE canonical_name LIKE ? OR ticker LIKE ? OR exchange LIKE ? OR description LIKE ?
                   OR nuclear_exposure_note LIKE ? OR investability_note LIKE ? OR open_questions LIKE ?
                ORDER BY
                  CASE WHEN UPPER(COALESCE(ticker, '')) = UPPER(?) THEN 0 ELSE 1 END,
                  CASE entity_type
                    WHEN 'company' THEN 0
                    WHEN 'subsidiary' THEN 1
                    WHEN 'security' THEN 2
                    ELSE 3
                  END,
                  CASE WHEN canonical_name LIKE ? THEN 0 ELSE 1 END,
                  canonical_name
                LIMIT ?
                """, arguments: [like, like, like, like, like, like, like, trimmed, like, limitPerCategory * 2])
            for row in entityRows {
                let entity = Self.entity(from: row)
                results.append(AtlasSearchResult(
                    id: "entity:\(entity.id)",
                    category: Self.searchCategory(for: entity.entityType),
                    title: entity.canonicalName,
                    subtitle: [entity.publicStatus.displayName, entity.ticker, entity.exchange].compactMap { $0 }.joined(separator: " · "),
                    entityID: entity.id
                ))
            }

            let componentRows = try Row.fetchAll(db, sql: """
                SELECT * FROM components
                WHERE name LIKE ? OR system_area LIKE ? OR description LIKE ?
                ORDER BY name
                LIMIT ?
                """, arguments: [like, like, like, limitPerCategory])
            results.append(contentsOf: componentRows.map { row in
                let component = Self.component(from: row)
                return AtlasSearchResult(
                    id: "component:\(component.id)",
                    category: .component,
                    title: component.name,
                    subtitle: component.systemArea ?? component.description ?? "",
                    componentID: component.id
                )
            })

            let certificationRows = try Row.fetchAll(db, sql: """
                SELECT * FROM certifications
                WHERE name LIKE ? OR issuer LIKE ? OR description LIKE ?
                ORDER BY name
                LIMIT ?
                """, arguments: [like, like, like, limitPerCategory])
            results.append(contentsOf: certificationRows.map { row in
                let certification = Self.certification(from: row)
                return AtlasSearchResult(
                    id: "certification:\(certification.id)",
                    category: .certification,
                    title: certification.name,
                    subtitle: certification.issuer ?? certification.description ?? "",
                    certificationID: certification.id
                )
            })

            let sourceRows = try Row.fetchAll(db, sql: """
                SELECT s.*, MAX(e.relationship_id) AS result_relationship_id
                FROM sources s
                LEFT JOIN evidence e ON e.source_id = s.id
                WHERE s.title LIKE ? OR s.publisher LIKE ? OR s.author LIKE ? OR s.accession_number LIKE ? OR s.url LIKE ?
                GROUP BY s.id
                ORDER BY s.trust_level DESC, s.title
                LIMIT ?
                """, arguments: [like, like, like, like, like, limitPerCategory])
            results.append(contentsOf: sourceRows.map { row in
                let source = Self.source(from: row)
                return AtlasSearchResult(
                    id: "source:\(source.id)",
                    category: .source,
                    title: source.title,
                    subtitle: "\(source.publisher) · trust \(source.trustLevel)",
                    relationshipID: row["result_relationship_id"]
                )
            })

            let watchlistRows = try Row.fetchAll(db, sql: """
                SELECT w.id AS watch_id, w.entity_id, w.thesis_note, w.open_questions, w.user_tags, e.canonical_name
                FROM watchlist_items w
                JOIN entities e ON e.id = w.entity_id
                WHERE w.thesis_note LIKE ? OR w.open_questions LIKE ? OR w.user_tags LIKE ? OR e.canonical_name LIKE ?
                ORDER BY w.updated_at DESC
                LIMIT ?
                """, arguments: [like, like, like, like, limitPerCategory])
            results.append(contentsOf: watchlistRows.map { row in
                let note = [row["thesis_note"] as String, row["open_questions"] as String, row["user_tags"] as String]
                    .filter { !$0.isEmpty }
                    .joined(separator: " · ")
                return AtlasSearchResult(
                    id: "watchlist:\(row["watch_id"] as String)",
                    category: .watchlistNote,
                    title: row["canonical_name"],
                    subtitle: Self.snippet(note),
                    entityID: row["entity_id"]
                )
            })

            return results
        }
    }

    public func loadGraph(filters: GraphFilters = GraphFilters()) throws -> GraphSnapshot {
        let raw = try dbQueue.read { db -> (nodes: [GraphNode], edges: [GraphEdge], hidden: Int) in
            let entityRows = try Row.fetchAll(db, sql: "SELECT * FROM entities")
            let componentRows = try Row.fetchAll(db, sql: "SELECT * FROM components")
            let certificationRows = try Row.fetchAll(db, sql: "SELECT * FROM certifications")
            let relationships = try Row.fetchAll(db, sql: """
                SELECT r.*, COUNT(e.id) AS evidence_count
                FROM relationships r
                LEFT JOIN evidence e ON e.relationship_id = r.id
                GROUP BY r.id
                ORDER BY r.confidence_score DESC
                """)
            let query = filters.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let relationshipSearchText: [String: String]
            if query.isEmpty {
                relationshipSearchText = [:]
            } else {
                let relationshipSearchRows = try Row.fetchAll(db, sql: """
                    SELECT r.id AS relationship_id,
                           GROUP_CONCAT(DISTINCT s.title || ' ' || s.publisher || ' ' || COALESCE(e.quote, '')) AS source_text
                    FROM relationships r
                    LEFT JOIN evidence e ON e.relationship_id = r.id
                    LEFT JOIN sources s ON s.id = e.source_id
                    GROUP BY r.id
                    """)
                relationshipSearchText = Dictionary(uniqueKeysWithValues: relationshipSearchRows.map { row in
                    (row["relationship_id"] as String, row["source_text"] as String? ?? "")
                })
            }

            let entities = Dictionary(uniqueKeysWithValues: entityRows.map { row in
                let entity = Self.entity(from: row)
                return (entity.id, entity)
            })
            let components = Dictionary(uniqueKeysWithValues: componentRows.map { row in
                let component = Self.component(from: row)
                return (component.id, component)
            })
            let certifications = Dictionary(uniqueKeysWithValues: certificationRows.map { row in
                let certification = Self.certification(from: row)
                return (certification.id, certification)
            })

            var nodesByID: [String: GraphNode] = [:]
            var edges: [GraphEdge] = []
            var hidden = 0

            for row in relationships {
                let relationship = Self.relationship(from: row)
                let evidenceCount: Int = row["evidence_count"]
                guard relationship.confidenceScore >= filters.minimumConfidence else {
                    hidden += 1
                    continue
                }
                guard filters.confidenceTiers.isEmpty || filters.confidenceTiers.contains(relationship.confidenceTier) else {
                    hidden += 1
                    continue
                }
                guard filters.predicates.isEmpty || filters.predicates.contains(relationship.predicate) else {
                    hidden += 1
                    continue
                }
                guard filters.includeInferred || relationship.predicate != .likelyRelatedTo else {
                    hidden += 1
                    continue
                }
                guard filters.componentIDs.isEmpty || relationship.objectComponentID.map(filters.componentIDs.contains) == true else {
                    hidden += 1
                    continue
                }

                guard let subject = entities[relationship.subjectEntityID] else {
                    hidden += 1
                    continue
                }
                let target = Self.targetNode(
                    relationship: relationship,
                    entities: entities,
                    components: components,
                    certifications: certifications
                )
                guard let target else {
                    hidden += 1
                    continue
                }

                guard Self.passesEntityFilters(subject, target: target, filters: filters) else {
                    hidden += 1
                    continue
                }
                let relationshipMatchesSearch: Bool
                if !query.isEmpty {
                    let haystack = [
                        subject.canonicalName,
                        target.label,
                        relationship.predicate.displayName,
                        relationshipSearchText[relationship.id] ?? ""
                    ]
                        .joined(separator: " ")
                        .lowercased()
                    guard haystack.contains(query) else {
                        hidden += 1
                        continue
                    }
                    relationshipMatchesSearch = true
                } else {
                    relationshipMatchesSearch = false
                }

                Self.upsertGraphNode(GraphNode(
                    id: subject.id,
                    label: subject.canonicalName,
                    type: subject.entityType,
                    publicStatus: subject.publicStatus,
                    countryCode: subject.countryCode
                ), highlighted: relationshipMatchesSearch, nodesByID: &nodesByID)
                Self.upsertGraphNode(target, highlighted: relationshipMatchesSearch, nodesByID: &nodesByID)
                edges.append(GraphEdge(
                    id: relationship.id,
                    sourceID: subject.id,
                    targetID: target.id,
                    predicate: relationship.predicate,
                    confidenceScore: relationship.confidenceScore,
                    confidenceTier: relationship.confidenceTier,
                    sourceCount: evidenceCount,
                    sourceTitles: [],
                    isInferred: relationship.predicate == .likelyRelatedTo,
                    hasUnsupportedDemoWarning: relationship.relationshipScope == "demo" && evidenceCount == 0
                ))
            }

            let pruned = Self.prune(nodes: Array(nodesByID.values), edges: edges, filters: filters)
            hidden += edges.count - pruned.edges.count
            let limited = Self.limitGraph(nodes: pruned.nodes, edges: pruned.edges, filters: filters)
            hidden += pruned.edges.count - limited.edges.count
            let sourceTitlesByRelationshipID = try Self.fetchSourceTitlesByRelationshipID(
                db: db,
                relationshipIDs: limited.edges.map(\.id)
            )
            let visibleEdges = limited.edges.map { edge in
                var copy = edge
                copy.sourceTitles = sourceTitlesByRelationshipID[edge.id] ?? []
                return copy
            }
            return (limited.nodes, visibleEdges, hidden)
        }

        let cached = layoutCache[filters.filterHash] ?? [:]
        let laidOutNodes = ForceLayoutEngine().layout(
            nodes: raw.nodes,
            edges: raw.edges,
            selectedNodeID: filters.selectedEntityID,
            cachedPositions: cached
        )
        layoutCache[filters.filterHash] = Dictionary(uniqueKeysWithValues: laidOutNodes.map { ($0.id, $0.position) })
        return GraphSnapshot(
            id: filters.filterHash,
            nodes: laidOutNodes,
            edges: raw.edges,
            stats: GraphStats(nodeCount: laidOutNodes.count, edgeCount: raw.edges.count, hiddenCount: raw.hidden)
        )
    }

    public func importAcceptedClaims(_ drafts: [ClaimDraft]) throws -> Int {
        let accepted = drafts.filter { $0.status == .accepted }
        guard !accepted.isEmpty else { return 0 }
        let invalidDrafts = accepted
            .map { InvalidImportDraft(id: $0.id, errors: Self.validationErrors(for: $0)) }
            .filter { !$0.errors.isEmpty }
        guard invalidDrafts.isEmpty else {
            throw ImportValidationError.invalidDrafts(invalidDrafts)
        }

        let normalizer = ClaimNormalizer()
        try dbQueue.write { db in
            for draft in accepted {
                let normalized = normalizer.normalize(draft)
                try Self.insertEntityIfMissing(normalized.subject, db: db)
                if let objectEntity = normalized.objectEntity {
                    try Self.insertEntityIfMissing(objectEntity, db: db)
                }
                if let component = normalized.component {
                    try Self.insertComponent(component, db: db)
                }
                if let certification = normalized.certification {
                    try Self.insertCertification(certification, db: db)
                }
                try Self.insertSource(normalized.source, db: db)
                try Self.insertRelationship(normalized.relationship, db: db)
                try Self.insertEvidence(normalized.evidence, db: db)
            }
            try Self.rebuildSearchIndex(db)
        }
        return accepted.count
    }

    public static func validationErrors(for draft: ClaimDraft) -> [String] {
        var errors: [String] = []
        if draft.subjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Missing subject")
        }
        let objectName = draft.objectName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let componentName = draft.componentName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let certificationName = draft.certificationName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasObject = objectName?.isEmpty == false
        let hasComponent = componentName?.isEmpty == false
        let hasCertification = certificationName?.isEmpty == false

        if !hasObject, !hasComponent, !hasCertification {
            errors.append("Missing object, component, or certification")
        }
        if [.suppliesComponent, .listedCapability].contains(draft.predicate), !hasComponent {
            errors.append("Component capability relationships must link to a component")
        }
        if draft.predicate == .certifiedFor, !hasCertification {
            errors.append("Certification relationships must link to a certification")
        }
        if draft.sourceTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Missing source title")
        }
        if draft.publisher.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Missing publisher")
        }
        if let score = draft.confidenceScore, !(0...100).contains(score) {
            errors.append("Confidence score must be between 0 and 100")
        }
        return errors
    }

    public func watchlist() throws -> [WatchlistDetail] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT w.id AS watch_id, w.entity_id AS watch_entity_id, w.thesis_note, w.open_questions AS watch_open_questions,
                       w.user_tags, w.created_at AS watch_created_at, w.updated_at AS watch_updated_at,
                       e.*
                FROM watchlist_items w
                JOIN entities e ON e.id = w.entity_id
                ORDER BY w.updated_at DESC
                """)
            return rows.map { row in
                let item = WatchlistItem(
                    id: row["watch_id"],
                    entityID: row["watch_entity_id"],
                    thesisNote: row["thesis_note"],
                    openQuestions: row["watch_open_questions"],
                    userTags: Self.tags(from: row["user_tags"] as String),
                    createdAt: DateParsing.parse(row["watch_created_at"] as String) ?? Date(),
                    updatedAt: DateParsing.parse(row["watch_updated_at"] as String) ?? Date()
                )
                return WatchlistDetail(item: item, entity: Self.entity(from: row))
            }
        }
    }

    public func addOrUpdateWatchlist(entityID: String, thesisNote: String, openQuestions: String, tags: [String]) throws {
        let now = DateParsing.requiredString(Date())
        try dbQueue.write { db in
            let id = Slug.watchlistID(entityID: entityID)
            try db.execute(sql: """
                INSERT INTO watchlist_items (id, entity_id, thesis_note, open_questions, user_tags, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                ON CONFLICT(id) DO UPDATE SET
                    thesis_note = excluded.thesis_note,
                    open_questions = excluded.open_questions,
                    user_tags = excluded.user_tags,
                    updated_at = excluded.updated_at
                """, arguments: [id, entityID, thesisNote, openQuestions, tags.joined(separator: ","), now, now])
            try Self.rebuildSearchIndex(db)
        }
    }

    private func exportDetails(relationshipIDs: [String]) throws -> (relationships: [Relationship], evidenceDetails: [EvidenceDetail]) {
        guard !relationshipIDs.isEmpty else { return ([], []) }

        return try dbQueue.read { db in
            var relationships: [Relationship] = []
            var evidenceDetails: [EvidenceDetail] = []

            for relationshipID in relationshipIDs {
                if let row = try Row.fetchOne(db, sql: "SELECT * FROM relationships WHERE id = ?", arguments: [relationshipID]) {
                    relationships.append(Self.relationship(from: row))
                }

                let rows = try Row.fetchAll(db, sql: """
                    SELECT e.*, s.id AS source_id_alias, s.title, s.source_type, s.publisher, s.author,
                           s.publication_date, s.access_date, s.url, s.accession_number, s.license_note,
                           s.archive_path, s.trust_level
                    FROM evidence e
                    JOIN sources s ON s.id = e.source_id
                    WHERE e.relationship_id = ?
                    ORDER BY s.trust_level DESC, e.created_at DESC
                    """, arguments: [relationshipID])
                evidenceDetails.append(contentsOf: rows.map { row in
                    EvidenceDetail(evidence: Self.evidence(from: row), source: Self.source(fromEvidenceJoin: row))
                })
            }

            return (relationships, evidenceDetails)
        }
    }

    public func exportSnapshot(_ snapshot: GraphSnapshot, to directory: URL) throws -> [URL] {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let relationshipIDs = snapshot.edges.map(\.id)
        let exportDetails = try exportDetails(relationshipIDs: relationshipIDs)
        let relationships = exportDetails.relationships
        let evidenceDetails = exportDetails.evidenceDetails
        let sourcesByID = evidenceDetails.reduce(into: [String: SourceDocument]()) { partialResult, detail in
            partialResult[detail.source.id] = detail.source
        }
        let sources = Array(sourcesByID.values)
            .sorted { $0.id < $1.id }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let jsonURL = directory.appendingPathComponent("selected-graph.json")
        let package = SelectedGraphExportPackage(
            snapshot: snapshot,
            relationships: relationships,
            evidence: evidenceDetails.map(\.evidence),
            sources: sources
        )
        try encoder.encode(package).write(to: jsonURL)

        let nodeRows = snapshot.nodes.map { node in
            [
                "id": node.id,
                "label": node.label,
                "type": node.type.rawValue,
                "public_status": node.publicStatus.rawValue,
                "country_code": node.countryCode ?? "",
                "degree": "\(node.degree)"
            ]
        }
        let edgeRows = snapshot.edges.map { edge in
            [
                "id": edge.id,
                "source_id": edge.sourceID,
                "target_id": edge.targetID,
                "predicate": edge.predicate.rawValue,
                "confidence_score": "\(edge.confidenceScore)",
                "confidence_tier": edge.confidenceTier.rawValue,
                "source_count": "\(edge.sourceCount)",
                "source_titles": edge.sourceTitles.joined(separator: "; ")
            ]
        }
        let relationshipRows = relationships.map { relationship in
            [
                "id": relationship.id,
                "subject_entity_id": relationship.subjectEntityID,
                "predicate": relationship.predicate.rawValue,
                "object_entity_id": relationship.objectEntityID ?? "",
                "object_component_id": relationship.objectComponentID ?? "",
                "object_certification_id": relationship.objectCertificationID ?? "",
                "object_text": relationship.objectText ?? "",
                "relationship_scope": relationship.relationshipScope ?? "",
                "confidence_score": "\(relationship.confidenceScore)",
                "confidence_tier": relationship.confidenceTier.rawValue,
                "review_status": relationship.reviewStatus.rawValue,
                "first_seen_date": DateParsing.string(relationship.firstSeenDate) ?? "",
                "last_seen_date": DateParsing.string(relationship.lastSeenDate) ?? ""
            ]
        }
        let evidenceRows = evidenceDetails.map { detail in
            [
                "id": detail.evidence.id,
                "relationship_id": detail.evidence.relationshipID,
                "source_id": detail.evidence.sourceID,
                "evidence_type": detail.evidence.evidenceType.rawValue,
                "quote": detail.evidence.quote ?? "",
                "page_number": detail.evidence.pageNumber.map(String.init) ?? "",
                "section_title": detail.evidence.sectionTitle ?? "",
                "confidence_delta": "\(detail.evidence.confidenceDelta)"
            ]
        }
        let sourceRows = sources.map { source in
            [
                "id": source.id,
                "title": source.title,
                "source_type": source.sourceType.rawValue,
                "publisher": source.publisher,
                "author": source.author ?? "",
                "publication_date": DateParsing.string(source.publicationDate) ?? "",
                "access_date": DateParsing.requiredString(source.accessDate),
                "url": source.url?.absoluteString ?? "",
                "accession_number": source.accessionNumber ?? "",
                "license_note": source.licenseNote ?? "",
                "archive_path": source.archivePath ?? "",
                "trust_level": "\(source.trustLevel)"
            ]
        }
        let nodesURL = directory.appendingPathComponent("nodes.csv")
        let edgesURL = directory.appendingPathComponent("edges.csv")
        let relationshipsURL = directory.appendingPathComponent("relationships.csv")
        let evidenceURL = directory.appendingPathComponent("evidence.csv")
        let sourcesURL = directory.appendingPathComponent("sources.csv")
        let graphMLURL = directory.appendingPathComponent("selected-graph.graphml")
        try CSV.encode(rows: nodeRows, headers: ["id", "label", "type", "public_status", "country_code", "degree"]).write(to: nodesURL, atomically: true, encoding: .utf8)
        try CSV.encode(rows: edgeRows, headers: ["id", "source_id", "target_id", "predicate", "confidence_score", "confidence_tier", "source_count", "source_titles"]).write(to: edgesURL, atomically: true, encoding: .utf8)
        try CSV.encode(
            rows: relationshipRows,
            headers: [
                "id", "subject_entity_id", "predicate", "object_entity_id", "object_component_id",
                "object_certification_id", "object_text", "relationship_scope", "confidence_score",
                "confidence_tier", "review_status", "first_seen_date", "last_seen_date"
            ]
        ).write(to: relationshipsURL, atomically: true, encoding: .utf8)
        try CSV.encode(
            rows: evidenceRows,
            headers: ["id", "relationship_id", "source_id", "evidence_type", "quote", "page_number", "section_title", "confidence_delta"]
        ).write(to: evidenceURL, atomically: true, encoding: .utf8)
        try CSV.encode(
            rows: sourceRows,
            headers: [
                "id", "title", "source_type", "publisher", "author", "publication_date",
                "access_date", "url", "accession_number", "license_note", "archive_path", "trust_level"
            ]
        ).write(to: sourcesURL, atomically: true, encoding: .utf8)
        try Self.graphML(snapshot: snapshot).write(to: graphMLURL, atomically: true, encoding: .utf8)
        return [jsonURL, nodesURL, edgesURL, relationshipsURL, evidenceURL, sourcesURL, graphMLURL]
    }

    static func graphML(snapshot: GraphSnapshot) -> String {
        let nodes = snapshot.nodes.map { node in
            """
              <node id="\(xmlEscaped(node.id))">
                <data key="label">\(xmlEscaped(node.label))</data>
                <data key="type">\(xmlEscaped(node.type.rawValue))</data>
                <data key="public_status">\(xmlEscaped(node.publicStatus.rawValue))</data>
                <data key="country_code">\(xmlEscaped(node.countryCode ?? ""))</data>
                <data key="degree">\(node.degree)</data>
              </node>
            """
        }.joined(separator: "\n")
        let edges = snapshot.edges.map { edge in
            """
              <edge id="\(xmlEscaped(edge.id))" source="\(xmlEscaped(edge.sourceID))" target="\(xmlEscaped(edge.targetID))">
                <data key="predicate">\(xmlEscaped(edge.predicate.rawValue))</data>
                <data key="confidence_score">\(edge.confidenceScore)</data>
                <data key="confidence_tier">\(xmlEscaped(edge.confidenceTier.rawValue))</data>
                <data key="source_count">\(edge.sourceCount)</data>
                <data key="source_titles">\(xmlEscaped(edge.sourceTitles.joined(separator: "; ")))</data>
              </edge>
            """
        }.joined(separator: "\n")

        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <graphml xmlns="http://graphml.graphdrawing.org/xmlns">
          <key id="label" for="node" attr.name="label" attr.type="string"/>
          <key id="type" for="node" attr.name="type" attr.type="string"/>
          <key id="public_status" for="node" attr.name="public_status" attr.type="string"/>
          <key id="country_code" for="node" attr.name="country_code" attr.type="string"/>
          <key id="degree" for="node" attr.name="degree" attr.type="int"/>
          <key id="predicate" for="edge" attr.name="predicate" attr.type="string"/>
          <key id="confidence_score" for="edge" attr.name="confidence_score" attr.type="int"/>
          <key id="confidence_tier" for="edge" attr.name="confidence_tier" attr.type="string"/>
          <key id="source_count" for="edge" attr.name="source_count" attr.type="int"/>
          <key id="source_titles" for="edge" attr.name="source_titles" attr.type="string"/>
          <graph id="selected-graph" edgedefault="directed">
        \(nodes)
        \(edges)
          </graph>
        </graphml>
        """
    }

    private static func xmlEscaped(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    public func validateEvidenceCoverage() throws -> [StoreValidationError] {
        try dbQueue.read { db in
            var errors: [StoreValidationError] = []
            let missing = try String.fetchAll(db, sql: """
                SELECT r.id
                FROM relationships r
                LEFT JOIN evidence e ON e.relationship_id = r.id
                WHERE COALESCE(r.relationship_scope, '') != 'demo'
                GROUP BY r.id
                HAVING COUNT(e.id) = 0
                """)
            errors.append(contentsOf: missing.map(StoreValidationError.relationshipMissingEvidence))

            let badSources = try String.fetchAll(db, sql: """
                SELECT id FROM sources
                WHERE title = '' OR publisher = '' OR access_date = '' OR source_type = ''
                """)
            errors.append(contentsOf: badSources.map(StoreValidationError.sourceMissingRequiredField))

            let entityRows = try Row.fetchAll(db, sql: "SELECT id, canonical_name, ticker, website_url FROM entities")
            for row in entityRows {
                let id: String = row["id"]
                let canonicalName: String = row["canonical_name"]
                let ticker: String? = row["ticker"]
                let suffix = id.split(separator: ":", maxSplits: 1).last.map(String.init)
                if suffix == nil || !id.contains(":") || suffix != Slug.make(canonicalName) {
                    errors.append(.entityIDNotStable(id))
                }
                if let ticker, !ticker.isEmpty, suffix?.lowercased() == Slug.make(ticker) {
                    errors.append(.tickerUsedAsEntityID(id))
                }
                let websiteURL: String? = row["website_url"]
                if let websiteURL, !Self.isNormalizedURL(websiteURL) {
                    errors.append(.entityWebsiteURLNotNormalized(id))
                }
            }

            let sourceRows = try Row.fetchAll(db, sql: "SELECT id, url FROM sources WHERE url IS NOT NULL AND url != ''")
            for row in sourceRows {
                let url: String = row["url"]
                if !Self.isNormalizedURL(url) {
                    errors.append(.sourceURLNotNormalized(row["id"]))
                }
            }

            let certificationRows = try Row.fetchAll(db, sql: "SELECT id, source_url FROM certifications WHERE source_url IS NOT NULL AND source_url != ''")
            for row in certificationRows {
                let url: String = row["source_url"]
                if !Self.isNormalizedURL(url) {
                    errors.append(.certificationURLNotNormalized(row["id"]))
                }
            }

            let badCertificationEdges = try String.fetchAll(db, sql: """
                SELECT id FROM relationships
                WHERE predicate = 'certified_for' AND COALESCE(object_certification_id, '') = ''
                """)
            errors.append(contentsOf: badCertificationEdges.map(StoreValidationError.certificationRelationshipMissingCertification))

            let badComponentEdges = try String.fetchAll(db, sql: """
                SELECT id FROM relationships
                WHERE predicate IN ('supplies_component', 'listed_capability') AND COALESCE(object_component_id, '') = ''
                """)
            errors.append(contentsOf: badComponentEdges.map(StoreValidationError.componentRelationshipMissingComponent))

            let relationshipRows = try Row.fetchAll(db, sql: "SELECT id, predicate, confidence_score, confidence_tier FROM relationships")
            for row in relationshipRows {
                let id: String = row["id"]
                let score: Int = row["confidence_score"]
                guard (0...100).contains(score) else {
                    errors.append(.relationshipConfidenceOutOfRange(id))
                    continue
                }
                let storedTier = ConfidenceTier(rawValue: row["confidence_tier"] as String)
                if storedTier != ConfidenceTier(score: score) {
                    errors.append(.relationshipConfidenceTierMismatch(id))
                }
                let predicate = RelationshipPredicate(rawValue: row["predicate"] as String)
                if predicate == .likelyRelatedTo, score >= 50 {
                    errors.append(.inferredRelationshipConfidenceTooHigh(id))
                }
            }
            return errors
        }
    }
}

private extension AtlasDatabase {
    static func isNormalizedURL(_ value: String) -> Bool {
        URLNormalizer.normalize(value)?.absoluteString == value
    }

    static func clearGeneratedPublicSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = 'public_seed'
            )
            """)
        try db.execute(sql: "DELETE FROM relationships WHERE relationship_scope = 'public_seed'")
        try db.execute(sql: """
            DELETE FROM sources
            WHERE (id = ? OR id LIKE 'source:ans:bg:profile-%')
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """, arguments: [PublicSeedDataset.collectionSourceID])
        try db.execute(sql: """
            DELETE FROM components
            WHERE (id = 'component:nuclear-supply-chain-services' OR id LIKE 'component:ans-bg-%')
              AND NOT EXISTS (
                  SELECT 1 FROM relationships WHERE relationships.object_component_id = components.id
              )
            """)
    }

    static func clearGeneratedPublicMarketSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [PublicMarketSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [PublicMarketSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE id IN (?, ?)
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """, arguments: [PublicMarketSeedDataset.sourceID, PublicMarketSeedDataset.exposureSourceID])
        try db.execute(sql: """
            DELETE FROM entities
            WHERE entity_type = 'security'
              AND id LIKE 'security:%-listed-security'
              AND NOT EXISTS (
                  SELECT 1 FROM relationships
                  WHERE relationships.subject_entity_id = entities.id
                     OR relationships.object_entity_id = entities.id
              )
            """)
    }

    static func clearGeneratedNRCVendorInspectionSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [NRCVendorInspectionSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [NRCVendorInspectionSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE id LIKE 'source:nrc:vendor-inspection:%'
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """)
    }

    static func clearGeneratedASMENuclearCertificateSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [ASMENuclearCertificateSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [ASMENuclearCertificateSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE (id = ? OR id LIKE 'source:asme:certificate:%')
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """, arguments: [ASMENuclearCertificateSeedDataset.directorySourceID])
        try db.execute(sql: """
            DELETE FROM certifications
            WHERE id LIKE 'certification:asme-%'
              AND NOT EXISTS (
                  SELECT 1 FROM relationships
                  WHERE relationships.object_certification_id = certifications.id
              )
            """)
    }

    static func clearGeneratedASMENQA1CertificationSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [ASMENQA1CertificationSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [ASMENQA1CertificationSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """, arguments: [ASMENQA1CertificationSeedDataset.sourceID])
        try db.execute(sql: """
            DELETE FROM entities
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM relationships
                  WHERE relationships.subject_entity_id = entities.id
                     OR relationships.object_entity_id = entities.id
              )
            """, arguments: [ASMENQA1CertificationSeedDataset.sourceEntityID])
        try db.execute(sql: """
            DELETE FROM certifications
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM relationships
                  WHERE relationships.object_certification_id = certifications.id
              )
            """, arguments: [ASMENQA1CertificationSeedDataset.certificationID])
    }

    static func clearGeneratedReactorProjectSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [ReactorProjectSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [ReactorProjectSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE (id LIKE 'source:doe:%'
                OR id LIKE 'source:southern-nuclear:%'
                OR id LIKE 'source:georgia-power:%'
                OR id LIKE 'source:bechtel:%'
                OR id LIKE 'source:sizewell-c:%'
                OR id LIKE 'source:opg:%'
                OR id LIKE 'source:terrapower:%')
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """)
    }

    static func clearGeneratedNEIComponentMapSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [NEIComponentMapSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [NEIComponentMapSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """, arguments: [NEIComponentMapSeedDataset.sourceID])
        try db.execute(sql: """
            DELETE FROM entities
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM relationships
                  WHERE relationships.subject_entity_id = entities.id
                     OR relationships.object_entity_id = entities.id
              )
            """, arguments: [NEIComponentMapSeedDataset.sourceEntityID])
        try db.execute(sql: """
            DELETE FROM components
            WHERE id LIKE 'component:nei-%'
              AND NOT EXISTS (
                  SELECT 1 FROM relationships WHERE relationships.object_component_id = components.id
              )
            """)
    }

    static func clearGeneratedIAEAPRISSeed(_ db: Database) throws {
        try db.execute(sql: """
            DELETE FROM evidence
            WHERE relationship_id IN (
                SELECT id FROM relationships WHERE relationship_scope = ?
            )
            """, arguments: [IAEAPRISSeedDataset.scope])
        try db.execute(
            sql: "DELETE FROM relationships WHERE relationship_scope = ?",
            arguments: [IAEAPRISSeedDataset.scope]
        )
        try db.execute(sql: """
            DELETE FROM sources
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM evidence WHERE evidence.source_id = sources.id
              )
            """, arguments: [IAEAPRISSeedDataset.sourceID])
        try db.execute(sql: """
            DELETE FROM entities
            WHERE id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM relationships
                  WHERE relationships.subject_entity_id = entities.id
                     OR relationships.object_entity_id = entities.id
              )
            """, arguments: [IAEAPRISSeedDataset.sourceEntityID])
    }

    static func insertEntity(_ entity: Entity, db: Database) throws {
        let now = DateParsing.requiredString(Date())
        try db.execute(sql: """
            INSERT INTO entities (
                id, canonical_name, entity_type, country_code, website_url, public_status, ticker, exchange,
                parent_entity_id, description, nuclear_exposure_note, bottleneck_score, evidence_strength,
                component_criticality, manual_market_cap_usd, investability_note, open_questions, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                canonical_name = excluded.canonical_name,
                entity_type = excluded.entity_type,
                country_code = COALESCE(excluded.country_code, entities.country_code),
                website_url = COALESCE(excluded.website_url, entities.website_url),
                public_status = CASE
                    WHEN excluded.public_status = 'unknown' THEN entities.public_status
                    ELSE excluded.public_status
                END,
                ticker = COALESCE(excluded.ticker, entities.ticker),
                exchange = COALESCE(excluded.exchange, entities.exchange),
                parent_entity_id = COALESCE(excluded.parent_entity_id, entities.parent_entity_id),
                description = COALESCE(excluded.description, entities.description),
                nuclear_exposure_note = COALESCE(excluded.nuclear_exposure_note, entities.nuclear_exposure_note),
                bottleneck_score = COALESCE(excluded.bottleneck_score, entities.bottleneck_score),
                evidence_strength = COALESCE(excluded.evidence_strength, entities.evidence_strength),
                component_criticality = COALESCE(excluded.component_criticality, entities.component_criticality),
                manual_market_cap_usd = COALESCE(excluded.manual_market_cap_usd, entities.manual_market_cap_usd),
                investability_note = COALESCE(excluded.investability_note, entities.investability_note),
                open_questions = COALESCE(excluded.open_questions, entities.open_questions),
                updated_at = excluded.updated_at
            """, arguments: [
                entity.id, entity.canonicalName, entity.entityType.rawValue, entity.countryCode,
                entity.websiteURL?.absoluteString, entity.publicStatus.rawValue, entity.ticker, entity.exchange,
                entity.parentEntityID, entity.description, entity.nuclearExposureNote, entity.bottleneckScore,
                entity.evidenceStrength, entity.componentCriticality, entity.manualMarketCapUSD,
                entity.investabilityNote, entity.openQuestions, now, now
            ])
    }

    static func insertEntityIfMissing(_ entity: Entity, db: Database) throws {
        let now = DateParsing.requiredString(Date())
        try db.execute(sql: """
            INSERT INTO entities (
                id, canonical_name, entity_type, country_code, website_url, public_status, ticker, exchange,
                parent_entity_id, description, nuclear_exposure_note, bottleneck_score, evidence_strength,
                component_criticality, manual_market_cap_usd, investability_note, open_questions, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                entity_type = CASE
                    WHEN entities.entity_type = 'unknown' THEN excluded.entity_type
                    ELSE entities.entity_type
                END,
                country_code = COALESCE(entities.country_code, excluded.country_code),
                website_url = COALESCE(entities.website_url, excluded.website_url),
                public_status = CASE
                    WHEN entities.public_status = 'unknown' AND excluded.public_status != 'unknown' THEN excluded.public_status
                    ELSE entities.public_status
                END,
                ticker = COALESCE(entities.ticker, excluded.ticker),
                exchange = COALESCE(entities.exchange, excluded.exchange),
                parent_entity_id = COALESCE(entities.parent_entity_id, excluded.parent_entity_id),
                description = COALESCE(entities.description, excluded.description),
                nuclear_exposure_note = COALESCE(entities.nuclear_exposure_note, excluded.nuclear_exposure_note),
                bottleneck_score = COALESCE(entities.bottleneck_score, excluded.bottleneck_score),
                evidence_strength = COALESCE(entities.evidence_strength, excluded.evidence_strength),
                component_criticality = COALESCE(entities.component_criticality, excluded.component_criticality),
                manual_market_cap_usd = COALESCE(entities.manual_market_cap_usd, excluded.manual_market_cap_usd),
                investability_note = COALESCE(entities.investability_note, excluded.investability_note),
                open_questions = COALESCE(entities.open_questions, excluded.open_questions),
                updated_at = excluded.updated_at
            """, arguments: [
                entity.id, entity.canonicalName, entity.entityType.rawValue, entity.countryCode,
                entity.websiteURL?.absoluteString, entity.publicStatus.rawValue, entity.ticker, entity.exchange,
                entity.parentEntityID, entity.description, entity.nuclearExposureNote, entity.bottleneckScore,
                entity.evidenceStrength, entity.componentCriticality, entity.manualMarketCapUSD,
                entity.investabilityNote, entity.openQuestions, now, now
            ])
    }

    static func insertComponent(_ component: Component, db: Database) throws {
        try db.execute(sql: """
            INSERT INTO components (id, name, parent_component_id, system_area, description)
            VALUES (?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                name = excluded.name,
                parent_component_id = COALESCE(excluded.parent_component_id, components.parent_component_id),
                system_area = COALESCE(excluded.system_area, components.system_area),
                description = COALESCE(excluded.description, components.description)
            """, arguments: [component.id, component.name, component.parentComponentID, component.systemArea, component.description])
    }

    static func insertCertification(_ certification: Certification, db: Database) throws {
        try db.execute(sql: """
            INSERT INTO certifications (id, name, issuer, description, source_url)
            VALUES (?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                name = excluded.name,
                issuer = COALESCE(excluded.issuer, certifications.issuer),
                description = COALESCE(excluded.description, certifications.description),
                source_url = COALESCE(excluded.source_url, certifications.source_url)
            """, arguments: [certification.id, certification.name, certification.issuer, certification.description, certification.sourceURL?.absoluteString])
    }

    static func insertSource(_ source: SourceDocument, db: Database) throws {
        try db.execute(sql: """
            INSERT INTO sources (
                id, title, source_type, publisher, author, publication_date, access_date, url,
                accession_number, license_note, archive_path, trust_level
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                title = excluded.title,
                source_type = excluded.source_type,
                publisher = excluded.publisher,
                author = COALESCE(excluded.author, sources.author),
                publication_date = COALESCE(excluded.publication_date, sources.publication_date),
                access_date = excluded.access_date,
                url = COALESCE(excluded.url, sources.url),
                accession_number = COALESCE(excluded.accession_number, sources.accession_number),
                license_note = COALESCE(excluded.license_note, sources.license_note),
                archive_path = COALESCE(excluded.archive_path, sources.archive_path),
                trust_level = excluded.trust_level
            """, arguments: [
                source.id, source.title, source.sourceType.rawValue, source.publisher, source.author,
                DateParsing.string(source.publicationDate), DateParsing.requiredString(source.accessDate),
                source.url?.absoluteString, source.accessionNumber, source.licenseNote, source.archivePath, source.trustLevel
            ])
    }

    static func insertRelationship(_ relationship: Relationship, db: Database) throws {
        let now = DateParsing.requiredString(Date())
        try db.execute(sql: """
            INSERT INTO relationships (
                id, subject_entity_id, predicate, object_entity_id, object_component_id, object_certification_id,
                object_text, relationship_scope, confidence_score, confidence_tier, review_status,
                first_seen_date, last_seen_date, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                confidence_score = excluded.confidence_score,
                confidence_tier = excluded.confidence_tier,
                review_status = excluded.review_status,
                last_seen_date = COALESCE(excluded.last_seen_date, relationships.last_seen_date),
                updated_at = excluded.updated_at
            """, arguments: [
                relationship.id, relationship.subjectEntityID, relationship.predicate.rawValue,
                relationship.objectEntityID, relationship.objectComponentID, relationship.objectCertificationID,
                relationship.objectText, relationship.relationshipScope, relationship.confidenceScore,
                relationship.confidenceTier.rawValue, relationship.reviewStatus.rawValue,
                DateParsing.string(relationship.firstSeenDate), DateParsing.string(relationship.lastSeenDate),
                now, now
            ])
    }

    static func insertEvidence(_ evidence: Evidence, db: Database) throws {
        let now = DateParsing.requiredString(Date())
        try db.execute(sql: """
            INSERT INTO evidence (
                id, relationship_id, source_id, evidence_type, quote, page_number, section_title, confidence_delta, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                quote = COALESCE(excluded.quote, evidence.quote),
                page_number = COALESCE(excluded.page_number, evidence.page_number),
                section_title = COALESCE(excluded.section_title, evidence.section_title),
                confidence_delta = excluded.confidence_delta
            """, arguments: [
                evidence.id, evidence.relationshipID, evidence.sourceID, evidence.evidenceType.rawValue,
                evidence.quote, evidence.pageNumber, evidence.sectionTitle, evidence.confidenceDelta, now
            ])
    }

    static func insertWatchlistItem(_ item: WatchlistItem, db: Database) throws {
        try db.execute(sql: """
            INSERT INTO watchlist_items (id, entity_id, thesis_note, open_questions, user_tags, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                thesis_note = excluded.thesis_note,
                open_questions = excluded.open_questions,
                user_tags = excluded.user_tags,
                updated_at = excluded.updated_at
            """, arguments: [
                item.id, item.entityID, item.thesisNote, item.openQuestions, item.userTags.joined(separator: ","),
                DateParsing.requiredString(item.createdAt), DateParsing.requiredString(item.updatedAt)
            ])
    }

    static func rebuildSearchIndex(_ db: Database) throws {
        try db.execute(sql: "DELETE FROM entity_search")
        let rows = try Row.fetchAll(db, sql: """
            SELECT e.id, e.canonical_name, e.description, e.ticker, e.nuclear_exposure_note, e.investability_note,
                   GROUP_CONCAT(DISTINCT a.alias) AS aliases,
                   GROUP_CONCAT(DISTINCT c.name) AS components,
                   GROUP_CONCAT(DISTINCT s.title) AS source_titles,
                   GROUP_CONCAT(DISTINCT w.thesis_note || ' ' || w.open_questions || ' ' || w.user_tags) AS notes
            FROM entities e
            LEFT JOIN entity_aliases a ON a.entity_id = e.id
            LEFT JOIN relationships r ON r.subject_entity_id = e.id OR r.object_entity_id = e.id
            LEFT JOIN components c ON c.id = r.object_component_id
            LEFT JOIN evidence ev ON ev.relationship_id = r.id
            LEFT JOIN sources s ON s.id = ev.source_id
            LEFT JOIN watchlist_items w ON w.entity_id = e.id
            GROUP BY e.id
            """)

        for row in rows {
            try db.execute(sql: """
                INSERT INTO entity_search (entity_id, canonical_name, aliases, description, components, ticker, source_titles, notes)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """, arguments: [
                    row["id"] as String,
                    row["canonical_name"] as String,
                    row["aliases"] as String?,
                    [row["description"] as String?, row["nuclear_exposure_note"] as String?, row["investability_note"] as String?]
                        .compactMap { $0 }
                        .joined(separator: " "),
                    row["components"] as String?,
                    row["ticker"] as String?,
                    row["source_titles"] as String?,
                    row["notes"] as String?
                ])
        }
    }

    static func entity(from row: Row) -> Entity {
        let website: String? = row["website_url"]
        return Entity(
            id: row["id"],
            canonicalName: row["canonical_name"],
            entityType: EntityType(rawValue: row["entity_type"] as String) ?? .unknown,
            countryCode: row["country_code"],
            websiteURL: website.flatMap(URL.init(string:)),
            publicStatus: PublicStatus(rawValue: row["public_status"] as String) ?? .unknown,
            ticker: row["ticker"],
            exchange: row["exchange"],
            parentEntityID: row["parent_entity_id"],
            description: row["description"],
            nuclearExposureNote: row["nuclear_exposure_note"],
            bottleneckScore: row["bottleneck_score"],
            evidenceStrength: row["evidence_strength"],
            componentCriticality: row["component_criticality"],
            manualMarketCapUSD: row["manual_market_cap_usd"],
            investabilityNote: row["investability_note"],
            openQuestions: row["open_questions"]
        )
    }

    static func component(from row: Row) -> Component {
        Component(
            id: row["id"],
            name: row["name"],
            parentComponentID: row["parent_component_id"],
            systemArea: row["system_area"],
            description: row["description"]
        )
    }

    static func certification(from row: Row) -> Certification {
        let sourceURL: String? = row["source_url"]
        return Certification(
            id: row["id"],
            name: row["name"],
            issuer: row["issuer"],
            description: row["description"],
            sourceURL: sourceURL.flatMap(URL.init(string:))
        )
    }

    private static func placeholders(count: Int) -> String {
        Array(repeating: "?", count: count).joined(separator: ", ")
    }

    private static func fetchEntityDictionary(db: Database, ids: Set<String>) throws -> [String: Entity] {
        guard !ids.isEmpty else { return [:] }
        let sortedIDs = ids.sorted()
        let rows = try Row.fetchAll(
            db,
            sql: "SELECT * FROM entities WHERE id IN (\(placeholders(count: sortedIDs.count)))",
            arguments: StatementArguments(sortedIDs)
        )
        return Dictionary(uniqueKeysWithValues: rows.map { row -> (String, Entity) in
            let entity = Self.entity(from: row)
            return (entity.id, entity)
        })
    }

    private static func fetchComponentDictionary(db: Database, ids: Set<String>) throws -> [String: Component] {
        guard !ids.isEmpty else { return [:] }
        let sortedIDs = ids.sorted()
        let rows = try Row.fetchAll(
            db,
            sql: "SELECT * FROM components WHERE id IN (\(placeholders(count: sortedIDs.count)))",
            arguments: StatementArguments(sortedIDs)
        )
        return Dictionary(uniqueKeysWithValues: rows.map { row -> (String, Component) in
            let component = Self.component(from: row)
            return (component.id, component)
        })
    }

    private static func fetchCertificationDictionary(db: Database, ids: Set<String>) throws -> [String: Certification] {
        guard !ids.isEmpty else { return [:] }
        let sortedIDs = ids.sorted()
        let rows = try Row.fetchAll(
            db,
            sql: "SELECT * FROM certifications WHERE id IN (\(placeholders(count: sortedIDs.count)))",
            arguments: StatementArguments(sortedIDs)
        )
        return Dictionary(uniqueKeysWithValues: rows.map { row -> (String, Certification) in
            let certification = Self.certification(from: row)
            return (certification.id, certification)
        })
    }

    private static func fetchSourceTitlesByRelationshipID(db: Database, relationshipIDs: [String]) throws -> [String: [String]] {
        guard !relationshipIDs.isEmpty else { return [:] }
        let uniqueIDs = Array(Set(relationshipIDs)).sorted()
        let rows = try Row.fetchAll(
            db,
            sql: """
                SELECT e.relationship_id, GROUP_CONCAT(DISTINCT s.title) AS source_titles
                FROM evidence e
                JOIN sources s ON s.id = e.source_id
                WHERE e.relationship_id IN (\(placeholders(count: uniqueIDs.count)))
                GROUP BY e.relationship_id
                """,
            arguments: StatementArguments(uniqueIDs)
        )
        return Dictionary(uniqueKeysWithValues: rows.map { row in
            (row["relationship_id"] as String, Self.csvList(row["source_titles"] as String?))
        })
    }

    static func source(from row: Row) -> SourceDocument {
        let url: String? = row["url"]
        return SourceDocument(
            id: row["id"],
            title: row["title"],
            sourceType: SourceType(rawValue: row["source_type"] as String) ?? .article,
            publisher: row["publisher"],
            author: row["author"],
            publicationDate: DateParsing.parse(row["publication_date"] as String?),
            accessDate: DateParsing.parse(row["access_date"] as String) ?? Date(),
            url: url.flatMap(URL.init(string:)),
            accessionNumber: row["accession_number"],
            licenseNote: row["license_note"],
            archivePath: row["archive_path"],
            trustLevel: row["trust_level"]
        )
    }

    static func source(fromEvidenceJoin row: Row) -> SourceDocument {
        let url: String? = row["url"]
        return SourceDocument(
            id: row["source_id_alias"],
            title: row["title"],
            sourceType: SourceType(rawValue: row["source_type"] as String) ?? .article,
            publisher: row["publisher"],
            author: row["author"],
            publicationDate: DateParsing.parse(row["publication_date"] as String?),
            accessDate: DateParsing.parse(row["access_date"] as String) ?? Date(),
            url: url.flatMap(URL.init(string:)),
            accessionNumber: row["accession_number"],
            licenseNote: row["license_note"],
            archivePath: row["archive_path"],
            trustLevel: row["trust_level"]
        )
    }

    static func relationship(from row: Row) -> Relationship {
        Relationship(
            id: row["id"],
            subjectEntityID: row["subject_entity_id"],
            predicate: RelationshipPredicate(rawValue: row["predicate"] as String) ?? .mentions,
            objectEntityID: row["object_entity_id"],
            objectComponentID: row["object_component_id"],
            objectCertificationID: row["object_certification_id"],
            objectText: row["object_text"],
            relationshipScope: row["relationship_scope"],
            confidenceScore: row["confidence_score"],
            confidenceTier: ConfidenceTier(rawValue: row["confidence_tier"] as String),
            reviewStatus: ReviewStatus(rawValue: row["review_status"] as String) ?? .unreviewed,
            firstSeenDate: DateParsing.parse(row["first_seen_date"] as String?),
            lastSeenDate: DateParsing.parse(row["last_seen_date"] as String?)
        )
    }

    static func evidence(from row: Row) -> Evidence {
        Evidence(
            id: row["id"],
            relationshipID: row["relationship_id"],
            sourceID: row["source_id"],
            evidenceType: EvidenceType(rawValue: row["evidence_type"] as String) ?? .genericArticle,
            quote: row["quote"],
            pageNumber: row["page_number"],
            sectionTitle: row["section_title"],
            confidenceDelta: row["confidence_delta"]
        )
    }

    static func upsertGraphNode(_ node: GraphNode, highlighted: Bool, nodesByID: inout [String: GraphNode]) {
        var copy = nodesByID[node.id] ?? node
        copy.isHighlighted = copy.isHighlighted || node.isHighlighted || highlighted
        nodesByID[node.id] = copy
    }

    static func targetNode(
        relationship: Relationship,
        entities: [String: Entity],
        components: [String: Component],
        certifications: [String: Certification]
    ) -> GraphNode? {
        if let id = relationship.objectEntityID, let entity = entities[id] {
            return GraphNode(id: entity.id, label: entity.canonicalName, type: entity.entityType, publicStatus: entity.publicStatus, countryCode: entity.countryCode)
        }
        if let id = relationship.objectComponentID, let component = components[id] {
            return GraphNode(id: component.id, label: component.name, type: .component, publicStatus: .unknown)
        }
        if let id = relationship.objectCertificationID, let certification = certifications[id] {
            return GraphNode(id: certification.id, label: certification.name, type: .certification, publicStatus: .unknown)
        }
        if let text = relationship.objectText, !text.isEmpty {
            let id = "text:\(Slug.stableHex(text))"
            return GraphNode(id: id, label: text, type: .unknown, publicStatus: .unknown)
        }
        return nil
    }

    static func targetSummary(
        relationship: Relationship,
        entities: [String: Entity],
        components: [String: Component],
        certifications: [String: Certification]
    ) -> (String, String, EntityType)? {
        if let id = relationship.objectEntityID, let entity = entities[id] {
            return (entity.id, entity.canonicalName, entity.entityType)
        }
        if let id = relationship.objectComponentID, let component = components[id] {
            return (component.id, component.name, .component)
        }
        if let id = relationship.objectCertificationID, let certification = certifications[id] {
            return (certification.id, certification.name, .certification)
        }
        if let text = relationship.objectText, !text.isEmpty {
            return ("text:\(Slug.stableHex(text))", text, .unknown)
        }
        return nil
    }

    static func searchCategory(for type: EntityType) -> AtlasSearchCategory {
        switch type {
        case .company, .subsidiary, .facility, .security:
            .company
        case .reactorProject, .reactorDesign:
            .project
        default:
            .entity
        }
    }

    static func snippet(_ text: String, maxLength: Int = 96) -> String {
        guard text.count > maxLength else { return text }
        let end = text.index(text.startIndex, offsetBy: maxLength)
        return "\(text[..<end])..."
    }

    static func duplicateKey(_ name: String) -> String {
        var words = Slug.make(name).split(separator: "-").map(String.init)
        let suffixes: Set<String> = ["inc", "llc", "ltd", "limited", "corp", "corporation", "company", "co", "gmbh", "sa", "ag", "plc", "holdings", "group"]
        words.removeAll { suffixes.contains($0) }
        return words.joined(separator: "-")
    }

    static func publicEquityResearchScore(
        entity: Entity,
        relationshipCount: Int,
        evidenceCount: Int,
        bestSourceTrust: Int,
        qualifiedSourceCount: Int
    ) -> Int {
        let sourceScore = min(22, bestSourceTrust / 4)
        let qualifiedScore = min(22, qualifiedSourceCount * 5)
        let evidenceScore = min(18, evidenceCount / 20)
        let relationshipScore = min(12, relationshipCount / 40)
        let entityScore = (entity.evidenceStrength ?? 0) / 12
            + (entity.componentCriticality ?? 0) / 15
            + (entity.bottleneckScore ?? 0) / 12
        return min(100, sourceScore + qualifiedScore + evidenceScore + relationshipScore + entityScore)
    }

    static func publicEquityRankingSignals(
        entity: Entity,
        relationshipCount: Int,
        evidenceCount: Int,
        bestSourceTrust: Int,
        qualifiedSourceCount: Int
    ) -> [String] {
        var signals: [String] = []
        if qualifiedSourceCount > 0 {
            signals.append("\(qualifiedSourceCount) regulator/cert/filing signals")
        }
        if bestSourceTrust > 0 {
            signals.append("best source trust \(bestSourceTrust)")
        }
        if evidenceCount > 0 {
            signals.append("\(evidenceCount) evidence rows")
        }
        if relationshipCount > 0 {
            signals.append("\(relationshipCount) graph links")
        }
        if let evidenceStrength = entity.evidenceStrength, evidenceStrength > 0 {
            signals.append("entity evidence \(evidenceStrength)")
        }
        return signals
    }

    static func passesEntityFilters(_ subject: Entity, target: GraphNode, filters: GraphFilters) -> Bool {
        if !filters.countryCodes.isEmpty {
            let subjectPasses = subject.countryCode.map(filters.countryCodes.contains) == true
            let targetPasses = target.countryCode.map(filters.countryCodes.contains) == true
            guard subjectPasses || targetPasses else { return false }
        }
        if !filters.publicStatuses.isEmpty {
            guard filters.publicStatuses.contains(subject.publicStatus) || filters.publicStatuses.contains(target.publicStatus) else {
                return false
            }
        }
        return true
    }

    static func prune(nodes: [GraphNode], edges: [GraphEdge], filters: GraphFilters) -> (nodes: [GraphNode], edges: [GraphEdge]) {
        guard let selected = filters.selectedEntityID, filters.depth >= 0 else {
            return (nodes, edges)
        }
        let nodeIDs = Set(nodes.map(\.id))
        guard nodeIDs.contains(selected) else { return (nodes, edges) }

        var adjacency: [String: Set<String>] = [:]
        for edge in edges {
            adjacency[edge.sourceID, default: []].insert(edge.targetID)
            adjacency[edge.targetID, default: []].insert(edge.sourceID)
        }

        var reachable: Set<String> = [selected]
        var frontier: Set<String> = [selected]
        for _ in 0..<filters.depth {
            var next: Set<String> = []
            for id in frontier {
                next.formUnion(adjacency[id, default: []])
            }
            next.subtract(reachable)
            reachable.formUnion(next)
            frontier = next
        }

        return (
            nodes.filter { reachable.contains($0.id) },
            edges.filter { reachable.contains($0.sourceID) && reachable.contains($0.targetID) }
        )
    }

    static func limitGraph(nodes: [GraphNode], edges: [GraphEdge], filters: GraphFilters) -> (nodes: [GraphNode], edges: [GraphEdge]) {
        let hasFocus = !filters.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || filters.selectedEntityID != nil
            || !filters.componentIDs.isEmpty
            || !filters.countryCodes.isEmpty
            || !filters.confidenceTiers.isEmpty
            || !filters.publicStatuses.isEmpty
            || !filters.predicates.isEmpty
            || filters.minimumConfidence > 30
        let limit = filters.edgeLimit.resolvedLimit(hasFocus: hasFocus)
        guard edges.count > limit else { return (nodes, edges) }

        let selectedID = filters.selectedEntityID
        let keptEdges = edges.sorted { lhs, rhs in
            let lhsSelected = selectedID.map { lhs.sourceID == $0 || lhs.targetID == $0 } ?? false
            let rhsSelected = selectedID.map { rhs.sourceID == $0 || rhs.targetID == $0 } ?? false
            if lhsSelected != rhsSelected { return lhsSelected }
            if lhs.confidenceScore != rhs.confidenceScore { return lhs.confidenceScore > rhs.confidenceScore }
            if lhs.sourceCount != rhs.sourceCount { return lhs.sourceCount > rhs.sourceCount }
            return lhs.id < rhs.id
        }
        .prefix(limit)

        var keptNodeIDs = Set<String>()
        for edge in keptEdges {
            keptNodeIDs.insert(edge.sourceID)
            keptNodeIDs.insert(edge.targetID)
        }

        return (
            nodes.filter { keptNodeIDs.contains($0.id) },
            Array(keptEdges)
        )
    }

    static func tags(from string: String) -> [String] {
        string.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    static func csvList(_ string: String?) -> [String] {
        string?
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty } ?? []
    }
}
