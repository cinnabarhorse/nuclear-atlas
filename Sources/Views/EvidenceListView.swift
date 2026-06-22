import GraphStore
import Scoring
import SwiftUI
import Utilities

struct EvidenceListView: View {
    var title = "Evidence"
    var details: [EvidenceDetail]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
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
                            Text(SourceQuality.label(for: detail.source.trustLevel))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text("\(detail.source.publisher) · \(detail.source.sourceType.rawValue.replacingOccurrences(of: "_", with: " ")) · trust \(detail.source.trustLevel)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 8) {
                            Text(detail.evidence.evidenceType.displayName)
                            if let publicationDate = detail.source.publicationDate {
                                Text(DateParsing.requiredString(publicationDate))
                            }
                            Text("Accessed \(DateParsing.requiredString(detail.source.accessDate))")
                        }
                        .font(.caption2)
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
