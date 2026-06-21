import CoreModels
import Foundation

public struct EntityRepository: Sendable {
    private let database: AtlasDatabase

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public func all() throws -> [Entity] {
        try database.entities()
    }

    public func search(_ query: String) throws -> [Entity] {
        try database.searchEntities(query)
    }

    public func find(id: String) throws -> Entity? {
        try database.entity(id: id)
    }
}
