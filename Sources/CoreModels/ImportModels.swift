import Foundation

public struct ImportJob: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var fileName: String
    public var sourceKind: SourceKind
    public var createdAt: Date
    public var status: ImportDraftStatus
    public var summary: String

    public init(
        id: String = UUID().uuidString,
        fileName: String,
        sourceKind: SourceKind,
        createdAt: Date = Date(),
        status: ImportDraftStatus = .pending,
        summary: String = ""
    ) {
        self.id = id
        self.fileName = fileName
        self.sourceKind = sourceKind
        self.createdAt = createdAt
        self.status = status
        self.summary = summary
    }
}

public struct ClaimDraft: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var subjectName: String
    public var subjectEntityID: String?
    public var subjectEntityType: EntityType?
    public var subjectPublicStatus: PublicStatus?
    public var subjectTicker: String?
    public var subjectExchange: String?
    public var predicate: RelationshipPredicate
    public var objectName: String?
    public var objectEntityID: String?
    public var objectEntityType: EntityType?
    public var objectPublicStatus: PublicStatus?
    public var objectTicker: String?
    public var objectExchange: String?
    public var componentName: String?
    public var componentID: String?
    public var certificationName: String?
    public var certificationID: String?
    public var sourceTitle: String
    public var sourceURL: URL?
    public var publisher: String
    public var evidenceType: EvidenceType
    public var quote: String?
    public var confidenceScore: Int?
    public var status: ImportDraftStatus
    public var validationErrors: [String]

    public init(
        id: String = UUID().uuidString,
        subjectName: String,
        subjectEntityID: String? = nil,
        subjectEntityType: EntityType? = nil,
        subjectPublicStatus: PublicStatus? = nil,
        subjectTicker: String? = nil,
        subjectExchange: String? = nil,
        predicate: RelationshipPredicate,
        objectName: String? = nil,
        objectEntityID: String? = nil,
        objectEntityType: EntityType? = nil,
        objectPublicStatus: PublicStatus? = nil,
        objectTicker: String? = nil,
        objectExchange: String? = nil,
        componentName: String? = nil,
        componentID: String? = nil,
        certificationName: String? = nil,
        certificationID: String? = nil,
        sourceTitle: String,
        sourceURL: URL? = nil,
        publisher: String,
        evidenceType: EvidenceType,
        quote: String? = nil,
        confidenceScore: Int? = nil,
        status: ImportDraftStatus = .pending,
        validationErrors: [String] = []
    ) {
        self.id = id
        self.subjectName = subjectName
        self.subjectEntityID = subjectEntityID
        self.subjectEntityType = subjectEntityType
        self.subjectPublicStatus = subjectPublicStatus
        self.subjectTicker = subjectTicker
        self.subjectExchange = subjectExchange
        self.predicate = predicate
        self.objectName = objectName
        self.objectEntityID = objectEntityID
        self.objectEntityType = objectEntityType
        self.objectPublicStatus = objectPublicStatus
        self.objectTicker = objectTicker
        self.objectExchange = objectExchange
        self.componentName = componentName
        self.componentID = componentID
        self.certificationName = certificationName
        self.certificationID = certificationID
        self.sourceTitle = sourceTitle
        self.sourceURL = sourceURL
        self.publisher = publisher
        self.evidenceType = evidenceType
        self.quote = quote
        self.confidenceScore = confidenceScore
        self.status = status
        self.validationErrors = validationErrors
    }
}

public struct NormalizedClaim: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var subject: Entity
    public var objectEntity: Entity?
    public var component: Component?
    public var certification: Certification?
    public var relationship: Relationship
    public var source: SourceDocument
    public var evidence: Evidence

    public init(id: String, subject: Entity, objectEntity: Entity?, component: Component?, certification: Certification?, relationship: Relationship, source: SourceDocument, evidence: Evidence) {
        self.id = id
        self.subject = subject
        self.objectEntity = objectEntity
        self.component = component
        self.certification = certification
        self.relationship = relationship
        self.source = source
        self.evidence = evidence
    }
}

public struct RawSourceDocument: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var title: String
    public var url: URL?
    public var fetchedAt: Date
    public var body: String

    public init(id: String = UUID().uuidString, title: String, url: URL? = nil, fetchedAt: Date = Date(), body: String) {
        self.id = id
        self.title = title
        self.url = url
        self.fetchedAt = fetchedAt
        self.body = body
    }
}

public struct AdapterConfiguration: Codable, Hashable, Sendable {
    public var localFileURL: URL?
    public var requestURL: URL?
    public var options: [String: String]

    public init(localFileURL: URL? = nil, requestURL: URL? = nil, options: [String: String] = [:]) {
        self.localFileURL = localFileURL
        self.requestURL = requestURL
        self.options = options
    }
}
