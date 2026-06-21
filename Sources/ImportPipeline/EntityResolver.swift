import CoreModels
import Foundation
import Utilities

public struct EntityResolver: Sendable {
    public init() {}

    public func resolve(name: String, candidates: [Entity]) -> Entity? {
        let slug = Slug.make(name)
        if let exact = candidates.first(where: { Slug.make($0.canonicalName) == slug }) {
            return exact
        }
        return candidates.first { entity in
            entity.canonicalName.localizedCaseInsensitiveContains(name)
                || name.localizedCaseInsensitiveContains(entity.canonicalName)
        }
    }
}
