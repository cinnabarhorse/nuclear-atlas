import SwiftUI
import UniformTypeIdentifiers

public struct AtlasRootView: View {
    @ObservedObject private var model: AtlasAppModel
    @State private var isImportingFile = false

    public init(model: AtlasAppModel) {
        self.model = model
    }

    public var body: some View {
        NavigationSplitView {
            SidebarView(model: model, isImportingFile: $isImportingFile)
                .navigationSplitViewColumnWidth(min: 260, ideal: 300, max: 360)
        } content: {
            content
                .navigationSplitViewColumnWidth(min: 520, ideal: 820)
        } detail: {
            InspectorPanelView(model: model)
                .navigationSplitViewColumnWidth(min: 300, ideal: 360, max: 460)
        }
        .fileImporter(
            isPresented: $isImportingFile,
            allowedContentTypes: [.commaSeparatedText, .json, .plainText, .html, .pdf],
            allowsMultipleSelection: false
        ) { result in
            if case let .success(urls) = result, let url = urls.first {
                model.importFile(url: url)
            }
        }
        .alert("Import or database error", isPresented: Binding(
            get: { model.errorMessage != nil },
            set: { if !$0 { model.clearError() } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.errorMessage ?? "")
        }
        .task {
            model.start()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.selectedSection {
        case .home:
            HomeDashboardView(model: model)
        case .companies:
            CompanyDirectoryView(model: model)
        case .publicIssuers:
            PublicIssuersView(model: model)
        case .graph:
            GraphExplorerView(model: model)
        case .components:
            ComponentTaxonomyView(model: model)
        case .imports:
            ImportReviewView(model: model)
        case .watchlist:
            WatchlistView(model: model)
        case .settings:
            SettingsView(model: model)
        }
    }
}
