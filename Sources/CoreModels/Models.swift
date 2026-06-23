import Foundation

public struct Entity: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var canonicalName: String
    public var entityType: EntityType
    public var countryCode: String?
    public var websiteURL: URL?
    public var publicStatus: PublicStatus
    public var ticker: String?
    public var exchange: String?
    public var parentEntityID: String?
    public var description: String?
    public var nuclearExposureNote: String?
    public var bottleneckScore: Int?
    public var evidenceStrength: Int?
    public var componentCriticality: Int?
    public var manualMarketCapUSD: Int?
    public var investabilityNote: String?
    public var openQuestions: String?

    public init(
        id: String,
        canonicalName: String,
        entityType: EntityType,
        countryCode: String? = nil,
        websiteURL: URL? = nil,
        publicStatus: PublicStatus = .unknown,
        ticker: String? = nil,
        exchange: String? = nil,
        parentEntityID: String? = nil,
        description: String? = nil,
        nuclearExposureNote: String? = nil,
        bottleneckScore: Int? = nil,
        evidenceStrength: Int? = nil,
        componentCriticality: Int? = nil,
        manualMarketCapUSD: Int? = nil,
        investabilityNote: String? = nil,
        openQuestions: String? = nil
    ) {
        self.id = id
        self.canonicalName = canonicalName
        self.entityType = entityType
        self.countryCode = countryCode
        self.websiteURL = websiteURL
        self.publicStatus = publicStatus
        self.ticker = ticker
        self.exchange = exchange
        self.parentEntityID = parentEntityID
        self.description = description
        self.nuclearExposureNote = nuclearExposureNote
        self.bottleneckScore = bottleneckScore
        self.evidenceStrength = evidenceStrength
        self.componentCriticality = componentCriticality
        self.manualMarketCapUSD = manualMarketCapUSD
        self.investabilityNote = investabilityNote
        self.openQuestions = openQuestions
    }
}

public struct Relationship: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var subjectEntityID: String
    public var predicate: RelationshipPredicate
    public var objectEntityID: String?
    public var objectComponentID: String?
    public var objectCertificationID: String?
    public var objectText: String?
    public var relationshipScope: String?
    public var confidenceScore: Int
    public var confidenceTier: ConfidenceTier
    public var reviewStatus: ReviewStatus
    public var firstSeenDate: Date?
    public var lastSeenDate: Date?

    public init(
        id: String,
        subjectEntityID: String,
        predicate: RelationshipPredicate,
        objectEntityID: String? = nil,
        objectComponentID: String? = nil,
        objectCertificationID: String? = nil,
        objectText: String? = nil,
        relationshipScope: String? = nil,
        confidenceScore: Int,
        confidenceTier: ConfidenceTier? = nil,
        reviewStatus: ReviewStatus = .unreviewed,
        firstSeenDate: Date? = nil,
        lastSeenDate: Date? = nil
    ) {
        self.id = id
        self.subjectEntityID = subjectEntityID
        self.predicate = predicate
        self.objectEntityID = objectEntityID
        self.objectComponentID = objectComponentID
        self.objectCertificationID = objectCertificationID
        self.objectText = objectText
        self.relationshipScope = relationshipScope
        self.confidenceScore = confidenceScore
        self.confidenceTier = confidenceTier ?? ConfidenceTier(score: confidenceScore)
        self.reviewStatus = reviewStatus
        self.firstSeenDate = firstSeenDate
        self.lastSeenDate = lastSeenDate
    }
}

public struct Evidence: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var relationshipID: String
    public var sourceID: String
    public var evidenceType: EvidenceType
    public var quote: String?
    public var pageNumber: Int?
    public var sectionTitle: String?
    public var confidenceDelta: Int

    public init(
        id: String,
        relationshipID: String,
        sourceID: String,
        evidenceType: EvidenceType,
        quote: String? = nil,
        pageNumber: Int? = nil,
        sectionTitle: String? = nil,
        confidenceDelta: Int = 0
    ) {
        self.id = id
        self.relationshipID = relationshipID
        self.sourceID = sourceID
        self.evidenceType = evidenceType
        self.quote = quote
        self.pageNumber = pageNumber
        self.sectionTitle = sectionTitle
        self.confidenceDelta = confidenceDelta
    }
}

public struct SourceDocument: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var title: String
    public var sourceType: SourceType
    public var publisher: String
    public var author: String?
    public var publicationDate: Date?
    public var accessDate: Date
    public var url: URL?
    public var accessionNumber: String?
    public var licenseNote: String?
    public var archivePath: String?
    public var trustLevel: Int

    public init(
        id: String,
        title: String,
        sourceType: SourceType,
        publisher: String,
        author: String? = nil,
        publicationDate: Date? = nil,
        accessDate: Date,
        url: URL? = nil,
        accessionNumber: String? = nil,
        licenseNote: String? = nil,
        archivePath: String? = nil,
        trustLevel: Int = 50
    ) {
        self.id = id
        self.title = title
        self.sourceType = sourceType
        self.publisher = publisher
        self.author = author
        self.publicationDate = publicationDate
        self.accessDate = accessDate
        self.url = url
        self.accessionNumber = accessionNumber
        self.licenseNote = licenseNote
        self.archivePath = archivePath
        self.trustLevel = trustLevel
    }
}

public struct Component: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var parentComponentID: String?
    public var systemArea: String?
    public var description: String?

    public init(id: String, name: String, parentComponentID: String? = nil, systemArea: String? = nil, description: String? = nil) {
        self.id = id
        self.name = name
        self.parentComponentID = parentComponentID
        self.systemArea = systemArea
        self.description = description
    }
}

public struct Certification: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var issuer: String?
    public var description: String?
    public var sourceURL: URL?

    public init(id: String, name: String, issuer: String? = nil, description: String? = nil, sourceURL: URL? = nil) {
        self.id = id
        self.name = name
        self.issuer = issuer
        self.description = description
        self.sourceURL = sourceURL
    }
}

public struct WatchlistItem: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var entityID: String
    public var thesisNote: String
    public var openQuestions: String
    public var userTags: [String]
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: String,
        entityID: String,
        thesisNote: String = "",
        openQuestions: String = "",
        userTags: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.entityID = entityID
        self.thesisNote = thesisNote
        self.openQuestions = openQuestions
        self.userTags = userTags
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
