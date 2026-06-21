import Foundation

public enum EntityType: String, Codable, CaseIterable, Sendable {
    case company
    case subsidiary
    case facility
    case reactorProject = "reactor_project"
    case reactorDesign = "reactor_design"
    case component
    case certification
    case sourceDocument = "source_document"
    case country
    case security
    case unknown

    public var displayName: String {
        switch self {
        case .reactorProject: "reactor project"
        case .reactorDesign: "reactor design"
        case .sourceDocument: "source document"
        default: rawValue.replacingOccurrences(of: "_", with: " ")
        }
    }
}

public enum RelationshipPredicate: String, Codable, CaseIterable, Sendable {
    case suppliesTo = "supplies_to"
    case contractedBy = "contracted_by"
    case certifiedFor = "certified_for"
    case listedCapability = "listed_capability"
    case inspectedBy = "inspected_by"
    case owns
    case operates
    case suppliesComponent = "supplies_component"
    case participatesInProject = "participates_in_project"
    case usesReactorDesign = "uses_reactor_design"
    case mentions
    case likelyRelatedTo = "likely_related_to"

    public var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ")
    }
}

public enum PublicStatus: String, Codable, CaseIterable, Sendable {
    case `public`
    case `private`
    case stateOwned = "state_owned"
    case subsidiary
    case unknown

    public var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

public enum ReviewStatus: String, Codable, CaseIterable, Sendable {
    case unreviewed
    case accepted
    case rejected
    case needsReview = "needs_review"
}

public enum EvidenceType: String, Codable, CaseIterable, Sendable {
    case regulatoryInspection = "regulatory_inspection"
    case companyFiling = "company_filing"
    case contractAnnouncement = "contract_announcement"
    case certificationRecord = "certification_record"
    case industryDirectory = "industry_directory"
    case companyWebsite = "company_website"
    case pressRelease = "press_release"
    case genericArticle = "generic_article"
    case userNote = "user_note"
    case demo

    public var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

public enum SourceType: String, Codable, CaseIterable, Sendable {
    case regulator
    case standardsBody = "standards_body"
    case filing
    case pressRelease = "press_release"
    case directory
    case companyWebsite = "company_website"
    case article
    case userNote = "user_note"
    case demo
}

public enum SourceKind: String, Codable, CaseIterable, Sendable {
    case csv
    case json
    case localFile = "local_file"
    case publicWeb = "public_web"
    case manual
}

public enum MatchQuality: String, Codable, CaseIterable, Sendable {
    case exact
    case alias
    case fuzzy
    case unknown
}

public enum ImportDraftStatus: String, Codable, CaseIterable, Sendable {
    case pending
    case accepted
    case rejected
    case error
}

public enum ConfidenceTier: String, Codable, CaseIterable, Sendable {
    case verifiedDirect = "verified_direct"
    case strongPublicEvidence = "strong_public_evidence"
    case qualifiedOrCapable = "qualified_or_capable"
    case weakInferred = "weak_inferred"
    case unverified

    public init(score: Int) {
        switch score {
        case 90...100:
            self = .verifiedDirect
        case 70...89:
            self = .strongPublicEvidence
        case 50...69:
            self = .qualifiedOrCapable
        case 30...49:
            self = .weakInferred
        default:
            self = .unverified
        }
    }

    public var displayName: String {
        switch self {
        case .verifiedDirect: "Verified direct"
        case .strongPublicEvidence: "Strong public evidence"
        case .qualifiedOrCapable: "Qualified or capable"
        case .weakInferred: "Weak inferred"
        case .unverified: "Unverified"
        }
    }
}
