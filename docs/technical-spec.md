# Nuclear Supply Atlas Technical Spec

## Stack

- UI: SwiftUI for macOS 14.
- Graph rendering: SwiftUI `Canvas` plus a deterministic local layout engine.
- Persistence: SQLite through GRDB.swift.
- Imports: CSV and JSON in v0.1, YAML deferred.
- Packaging: Swift Package Manager plus `NuclearSupplyAtlas.xcodeproj`. The Xcode project is a thin wrapper that delegates to `scripts/build-app.sh`, while `Package.swift` remains the source of truth.
- Tests: XCTest.
- Export: JSON, CSV, GraphML, and Markdown research artifacts in v0.1.
- Networking: no automatic background crawling in v0.2. Source adapters accept local public files and keep live fetchers disabled unless explicitly implemented later.

## Architecture

- `Sources/CoreModels`: plain Swift value models and enums for entities, relationships, evidence, sources, imports, confidence tiers, and watchlist data.
- `Sources/GraphStore`: GRDB migrations, deterministic inserts, demo/public ANS, SEC metadata, NRC vendor-inspection, ASME nuclear certificate, and reactor project/design seeding, FTS5 search, user-scaled graph snapshots, imports, evidence validation, watchlist persistence, duplicate merge, company evidence rollups, scored public equity candidates with optional manual market-cap, component-category, and qualified-source filters, computed component bottleneck summaries, regional exposure summaries, and JSON/CSV/GraphML graph exports.
- `Sources/GraphEngine`: graph snapshot types, filters, deterministic force layout tuned for larger public snapshots, fast deterministic large-graph placement for 10k/25k edge views, BFS pathfinder for entity-to-entity, entity-to-component, certification, reactor-project, and reactor-design graph targets, and centrality scoring. The app model filters searchable path endpoint controls, runs path queries against a path-focused local graph so canvas search/cap state does not hide valid routes, and loads relationship evidence summaries so each path edge can show source citations and evidence notes inline.
- `Sources/ImportPipeline`: CSV and JSON importers, claim normalization, entity resolution helpers, review queue, and adapter protocol.
- `Sources/DataSources`: manual ANS/ASME local CSV adapters, an NRC vendor inspection local CSV adapter, a local SEC EDGAR company ticker JSON adapter, a local saved HTML/PDF/text metadata adapter, and a source adapter registry with no automated scraping.
- `Sources/Scoring`: confidence scoring, source quality labels, and bottleneck scoring.
- `Sources/Views`: three-column SwiftUI app shell, graph explorer, company directory, inspectors, evidence trail, import review, component bottleneck lens and taxonomy, regional exposure lens, research radar, watchlist action queue, Markdown research/path/brief exports, watchlist, settings, and dashboard.

## Database

The store uses deterministic text IDs and migrations for:

- `entities`
- `entity_aliases`
- `components`
- `certifications`
- `sources`
- `relationships`
- `evidence`
- `watchlist_items`
- `entity_search` via SQLite FTS5

Validation rules enforce evidence coverage for non-demo relationships and required source metadata. Demo records are explicitly scoped as demo data. The public ANS seed stores directory profile sources and `listed_capability` evidence for its category relationships; the SEC metadata seed stores direct public ticker/exchange matches as `security` entities with regulator-backed `mentions` relationships and weaker review-needed public-parent exposure leads; the NRC seed stores official vendor inspection report sources as `inspected_by` relationships with `regulatory_inspection` evidence; the ASME seed stores active nuclear certificate-holder metadata as `certified_for` relationships with `certification_record` evidence; the reactor project seed stores Vogtle/AP1000, Sizewell C/EPR, Darlington SMR/BWRX-300, and Kemmerer Unit 1/Natrium owner, operator, design, and participant metadata as project/design relationships with public source evidence. Component bottleneck summaries are computed from the same local relationships and evidence, ranking component categories by supplier scarcity, criticality terms, source strength, and direct or parent-linked public issuer exposure. Regional exposure summaries group supplier-country relationships by company, component breadth, scarce critical categories, public issuer exposure, evidence count, and source quality. The default graph snapshot starts with a small rendering slice, and users can raise graph scale to 2k, 10k, or 25k matched edges while the Companies directory, search, profiles, inspectors, exports, and database queries still use the full local store.

## Import Flow

1. Read CSV or JSON.
2. Parse rows into `ClaimDraft` values.
3. Validate required subject, target, source title, and publisher fields.
4. Show editable drafts in `ImportReviewView`.
5. Accept or reject drafts after human review.
6. Write accepted claims in one SQLite transaction.
7. Rebuild FTS search.
8. Refresh graph, research lists, and duplicate candidates.

## Verification

Primary verification commands:

```sh
swift build
swift test
sh scripts/build-app.sh
xcodebuild -project NuclearSupplyAtlas.xcodeproj -scheme NuclearSupplyAtlas -configuration Debug build
```

The bundled app should then launch from `Build/NuclearSupplyAtlas.app`.
