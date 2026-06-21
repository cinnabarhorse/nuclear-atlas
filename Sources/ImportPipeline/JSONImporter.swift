import CoreModels
import Foundation

public struct JSONImporter: Sendable {
    public init() {}

    public func importClaims(data: Data) throws -> [ClaimDraft] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        if let drafts = try? decoder.decode([ClaimDraft].self, from: data) {
            return drafts
        }

        if let package = try? decoder.decode(GraphJSONPackage.self, from: data), !package.claims.isEmpty {
            return package.claims
        }

        throw ImportError.invalidJSON
    }
}

public struct GraphJSONPackage: Codable, Hashable, Sendable {
    public var claims: [ClaimDraft]
    public var entities: [Entity]
    public var relationships: [Relationship]
    public var evidence: [Evidence]
    public var sources: [SourceDocument]
    public var components: [Component]

    public init(
        claims: [ClaimDraft] = [],
        entities: [Entity] = [],
        relationships: [Relationship] = [],
        evidence: [Evidence] = [],
        sources: [SourceDocument] = [],
        components: [Component] = []
    ) {
        self.claims = claims
        self.entities = entities
        self.relationships = relationships
        self.evidence = evidence
        self.sources = sources
        self.components = components
    }

    private enum CodingKeys: String, CodingKey {
        case claims
        case entities
        case relationships
        case evidence
        case sources
        case components
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        claims = try container.decodeIfPresent([ClaimDraft].self, forKey: .claims) ?? []
        entities = try container.decodeIfPresent([Entity].self, forKey: .entities) ?? []
        relationships = try container.decodeIfPresent([Relationship].self, forKey: .relationships) ?? []
        evidence = try container.decodeIfPresent([Evidence].self, forKey: .evidence) ?? []
        sources = try container.decodeIfPresent([SourceDocument].self, forKey: .sources) ?? []
        components = try container.decodeIfPresent([Component].self, forKey: .components) ?? []
    }
}
