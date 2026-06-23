import CoreModels
import Foundation

public struct SearchRepository: Sendable {
    private let database: AtlasDatabase

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public func entities(matching query: String) throws -> [Entity] {
        try database.searchEntities(query)
    }

    public func catalog(matching query: String) throws -> [AtlasSearchResult] {
        try database.searchCatalog(query)
    }
}
