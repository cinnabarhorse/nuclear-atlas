import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        Form {
            Section("Database") {
                LabeledContent("Path") {
                    Text(model.database.databasePath)
                        .lineLimit(3)
                        .textSelection(.enabled)
                }
                Button {
                    model.exportCurrentGraph()
                } label: {
                    Label("Export selected graph", systemImage: "square.and.arrow.up")
                }
            }

            Section("Exports") {
                if model.exportedURLs.isEmpty {
                    Text("No export written this session.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(model.exportedURLs, id: \.self) { url in
                        Text(url.path)
                            .font(.caption)
                            .textSelection(.enabled)
                    }
                }
            }

            Section("Source Policy") {
                Label("Public data only", systemImage: "checkmark.shield")
                Label("No paid datasets or private audit files", systemImage: "lock")
                Label("No automatic scraping in v0.1", systemImage: "network.slash")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
    }
}
