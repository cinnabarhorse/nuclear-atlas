import GraphStore
import SwiftUI
import Views

@main
struct NuclearSupplyAtlasApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .frame(minWidth: 1_140, minHeight: 720)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Reload Demo Graph") {
                    NotificationCenter.default.post(name: .reloadAtlasGraph, object: nil)
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
            }
        }
    }
}

extension Notification.Name {
    static let reloadAtlasGraph = Notification.Name("NuclearSupplyAtlas.reloadGraph")
}
