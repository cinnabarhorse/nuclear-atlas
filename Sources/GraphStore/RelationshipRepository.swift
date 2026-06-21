import CoreModels
import Foundation

public struct RelationshipRepository: Sendable {
    private let database: AtlasDatabase

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public func find(id: String) throws -> Relationship? {
        try database.relationship(id: id)
    }
}
