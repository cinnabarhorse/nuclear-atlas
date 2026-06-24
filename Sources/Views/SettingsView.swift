import DataSources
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
                Button {
                    model.exportResearchBrief()
                } label: {
                    Label("Export research brief", systemImage: "doc.text")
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
                Label("No automatic scraping in v0.2", systemImage: "network.slash")
            }

            Section("Source Adapters") {
                ForEach(SourceAdapterRegistry.adapters) { adapter in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(adapter.displayName)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(adapter.acceptedExtensions.joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(adapter.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
    }
}
