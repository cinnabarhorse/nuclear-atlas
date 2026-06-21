import Foundation

public struct WatchlistRepository: Sendable {
    private let database: AtlasDatabase

    public init(database: AtlasDatabase) {
        self.database = database
    }

    public func items() throws -> [WatchlistDetail] {
        try database.watchlist()
    }

    public func save(entityID: String, thesisNote: String, openQuestions: String, tags: [String]) throws {
        try database.addOrUpdateWatchlist(entityID: entityID, thesisNote: thesisNote, openQuestions: openQuestions, tags: tags)
    }
}
