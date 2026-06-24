# Implementation Audit

This audit maps the product spec to the current v0.1 implementation. It is intentionally explicit so the project does not confuse a working MVP with the full roadmap.

## Completed

- Native macOS SwiftUI app shell with sidebar navigation and three-column graph/inspector layout.
- Local SQLite graph store with GRDB migrations, FTS5 entity search, deterministic IDs, demo/public seeding, and data policy validation.
- Core models for entities, relationships, evidence, sources, components, certifications, confidence tiers, import jobs, claim drafts, and graph snapshots.
- Required relationship predicates and confidence tiers.
- Deterministic confidence scoring engine with evidence type bases and documented modifiers.
- Public ANS Online Buyers Guide seed with 640 supplier profiles, 638 unique company entities after duplicate-name collapse, 2,452 product/service categories, and 29,614 directory-listed capability relationships mirrored under `data/public`.
- SEC ticker/exchange enrichment for 232 market rows: 181 direct issuer matches plus 51 review-needed public-parent exposure leads, with security nodes, regulator-backed ticker metadata, and weaker source-marked exposure evidence.
- NRC vendor QA inspection seed with 25 official report rows, accession-numbered source documents, `inspected_by` relationships, and `regulatory_inspection` evidence.
- ASME Certificate Holder Search seed with 402 active nuclear `N`, `N3`, `NPT`, `NS`, and `NV` certificate records, standards-body source metadata, five certification nodes, `certified_for` relationships, and `certification_record` evidence.
- ASME NQA-1 certification-program seed with official standards-body source metadata, a distinct NQA-1 Quality Program Certificate node, and source-backed `mentions` evidence.
- Reactor project/design starter seed with Vogtle Units 3 and 4/AP1000, Sizewell C/EPR, Darlington SMR/BWRX-300, Kemmerer Unit 1/Natrium, named owner/operator/developer/participant context, and pathfinding coverage for Doosan, Aecon, TerraPower, and Bechtel project-design workflows.
- NEI Supply Chain Map seed with 36 source-backed new-nuclear component-map rows for component-taxonomy navigation.
- IAEA PRIS seed with official United States country reactor-statistics references for Vogtle Units 3 and 4 project context.
- Combined bundled seed coverage of 979 company entities, 249 market-linked company exposures, 2,492 component categories, 30,363 relationships, 30,362 evidence rows, and 1,084 source records before user imports.
- Synthetic demo data under `data/demo`, clearly scoped as demo data.
- Home coverage stats and a searchable Companies directory that expose full company, ticker-linked market coverage, evidence, and source counts separately from the visible graph subset.
- Home research radar that deterministically highlights the top public issuer lead, component bottleneck, regional concentration, watchlist follow-up, and data-quality signal for the current atlas state.
- Graph explorer with Canvas rendering, pan, zoom, categorized local search, live search highlighting, node selection, edge selection, country, component, confidence score/tier, public/private, inferred-link, relationship-type filters, and graph scale controls for Auto, 2k, 10k, and 25k matched-edge views so the full public seed can be explored beyond the initial canvas slice.
- Edge inspector with confidence, evidence trail, and selected-relationship Markdown evidence-card export.
- Company profile with investor fields, parent/issuer linkage, compact ticker research trail, component exposure, certifications, partners, projects, source-backed relationship summaries, evidence sorted by source strength, and selected-company Markdown research-card export.
- Component bottleneck lens that ranks categories by supplier scarcity, criticality terms, source strength, and public issuer exposure, with direct actions to focus the graph or filter the public-equity research list.
- Component taxonomy view with search and graph-filter selection.
- Regional exposure lens that ranks supplier-country concentrations by company count, component breadth, public issuer exposure, scarce critical categories, and evidence strength, with direct graph-filter actions.
- Watchlist notes, tags, open questions, prioritized action queue, persistence, and Markdown research-card export.
- CSV and JSON importers.
- Editable import review queue with shared store/UI validation, accept, reject, and single-transaction write with no partial writes on invalid accepted drafts.
- Duplicate entity candidate detection and merge tool.
- Relationship pathfinder with searchable endpoint controls, source citations, evidence notes, Markdown source-trail export, and alternative BFS paths from entity starts to entity, component, certification, reactor project, or reactor design targets; path queries build a focused local graph from the selected endpoints instead of relying only on the currently filtered canvas.
- Dedicated public-issuer research view filtered by public status, confidence, evidence, source quality, component exposure text, optional manually entered market-cap range, and regulator/certification/filing support, now ranked with deterministic research scores and source-signal labels; Home links to the full list instead of only exposing the top preview rows, and the full filtered issuer list exports to CSV and Markdown.
- Selected graph export to JSON, CSV, and GraphML, including relationship, evidence, and source metadata.
- Research brief Markdown export covering radar signals, public issuer leads, component bottlenecks, regional concentrations, watchlist follow-ups, and current coverage counts.
- Source adapters for manual ASME/ANS local claim CSVs, NRC vendor inspection CSV metadata, local SEC EDGAR company ticker JSON metadata, and saved HTML/PDF/text source metadata; NRC inspection report metadata and SEC market exposure rows are seeded as curated public facts, not automatically crawled.
- Checked-in `NuclearSupplyAtlas.xcodeproj` with a shared scheme that builds the SwiftPM app bundle.
- Docs for data model, data sources, source quality, confidence scoring, contribution flow, product scope, and technical architecture.
- Pull request template and CSV claim-draft template for source-backed data contributions.
- XCTest coverage for utilities, parsing, categorized search, source adapter contracts, confidence scoring, bottleneck and regional exposure summaries, pathfinding and path export, migrations, public seed coverage, user-scaled graph snapshots, data policy validation, import atomicity, selected research-card and relationship evidence-card exports, public issuer list exports, research brief exports, evidence-backed JSON/CSV/GraphML graph exports, public equity candidates, company evidence ordering, watchlist action queues, and duplicate merges.

## Deferred Beyond v0.1

- Automated public-source scraping and live fetchers.
- Live stock prices, calculated market caps, valuation metrics, recommendations, price targets, and rankings framed as investment calls.
- Paid or private data integrations.
- Real-time procurement monitoring.
- LLM extraction pipeline.
- Cloud sync, accounts, and analytics.
- YAML support.
- Large-scale performance validation at the 50,000 node target.

## Current Acceptance Evidence

The implementation should be considered accepted only after these commands pass and the live app is checked:

```sh
swift build
swift test
sh scripts/build-app.sh
xcodebuild -project NuclearSupplyAtlas.xcodeproj -scheme NuclearSupplyAtlas -configuration Debug build
```

Runtime checks should confirm launch, public seed company/category/relationship counts, research radar actions, component bottleneck actions, regional exposure actions, graph rendering with hidden-edge count, search over the full seed, node profile, selected-company research-card export, edge evidence, selected-relationship evidence-card export, path source-trail export, public issuer export, research brief export, confidence filtering, CSV review draft editing, accepted import write, watchlist persistence/action queue, and graph export.
