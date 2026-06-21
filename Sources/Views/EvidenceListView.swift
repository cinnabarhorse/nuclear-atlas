import GraphStore
import SwiftUI

struct EvidenceListView: View {
    var details: [EvidenceDetail]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Evidence")
                .font(.headline)
            if details.isEmpty {
                Label("No source rows attached", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(details) { detail in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(detail.source.title)
                                .font(.subheadline.bold())
                            Spacer()
                            Text("\(detail.source.trustLevel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(detail.source.publisher)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let quote = detail.evidence.quote {
                            Text(quote)
                                .font(.caption)
                                .padding(8)
                                .background(.quaternary)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                        if let url = detail.source.url {
                            Link(url.absoluteString, destination: url)
                                .font(.caption)
                                .lineLimit(1)
                        }
                    }
                    Divider()
                }
            }
        }
    }
}
