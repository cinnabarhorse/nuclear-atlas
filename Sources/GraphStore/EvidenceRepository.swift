import Foundation

public struct EvidenceRepository: Sendable {
    private let database: AtlasDatabase

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public func evidenceDetails(relationshipID: String) throws -> [EvidenceDetail] {
        try database.evidenceDetails(relationshipID: relationshipID)
    }
}
