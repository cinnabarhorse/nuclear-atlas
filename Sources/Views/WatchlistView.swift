import SwiftUI

struct WatchlistView: View {
    @ObservedObject var model: AtlasAppModel

    var body: some View {
        List {
            if !model.watchlistActions.isEmpty {
                Section("Action Queue") {
                    ForEach(model.watchlistActions) { action in
                        Button {
                            model.openWatchlistAction(action)
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: action.systemImage)
                                    .foregroundStyle(.blue)
                                    .frame(width: 18)
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(action.entityName)
                                            .font(.subheadline.bold())
                                        Text("P\(action.priority)")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(.quaternary)
                                            .clipShape(RoundedRectangle(cornerRadius: 4))
                                    }
                                    Text(action.title)
                                        .font(.caption.bold())
                                    Text(action.detail)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            ForEach(model.watchlist) { detail in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(detail.entity.canonicalName)
                            .font(.headline)
                        Spacer()
                        if let ticker = detail.entity.ticker {
                            Text(ticker)
                                .font(.caption.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(.quaternary)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                        }
                    }
                    if !detail.item.thesisNote.isEmpty {
                        Text(detail.item.thesisNote)
                            .font(.callout)
                    }
                    if !detail.item.openQuestions.isEmpty {
                        Text(detail.item.openQuestions)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let context = model.watchlistContext[detail.entity.id] {
                        if !context.keyComponents.isEmpty {
                            Label(context.keyComponents.prefix(3).joined(separator: ", "), systemImage: "shippingbox")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if let evidence = context.recentEvidence.first {
                            Label(evidence.source.title, systemImage: "doc.text.magnifyingglass")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    HStack {
                        ForEach(detail.item.userTags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(.quaternary)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                        }
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    model.selectNode(id: detail.entity.id)
                }
            }
        }
        .navigationTitle("Watchlist")
        .toolbar {
            Button {
                model.exportWatchlistResearchCards()
            } label: {
                Label("Export cards", systemImage: "square.and.arrow.up")
            }
            Button {
                try? model.refreshWatchlist()
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
            }
        }
    }
}
