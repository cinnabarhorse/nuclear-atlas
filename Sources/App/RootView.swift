import GraphStore
import SwiftUI
import Views

struct RootView: View {
    @StateObject private var model: AtlasAppModel

    init() {
        let database: AtlasDatabase
        do {
            database = try AtlasDatabase.applicationSupport()
        } catch {
            database = try! AtlasDatabase.inMemory()
        }
        _model = StateObject(wrappedValue: AtlasAppModel(database: database))
    }

    var body: some View {
        AtlasRootView(model: model)
            .onReceive(NotificationCenter.default.publisher(for: .reloadAtlasGraph)) { _ in
                model.start()
            }
    }
}
