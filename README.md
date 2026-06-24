# Nuclear Supply Atlas

Nuclear Supply Atlas is an open-source native macOS app for exploring the nuclear supply chain as an evidence-backed graph. It is local-first: the SQLite database, imports, notes, watchlist, and exports stay on the Mac by default.

The app is built for research workflows, not stock recommendations. It helps users inspect companies, components, certifications, projects, relationship confidence, and source evidence.

## What v0.1 includes

- Native SwiftUI macOS app with a three-column research layout.
- SwiftUI Canvas graph with pan, zoom, categorized search, selection, country, component, confidence score/tier, inferred-link, public/private, relationship-type filters, and user-selectable graph scale controls up to 25,000 matched edges.
- Local SQLite persistence through GRDB.swift.
- Deterministic migrations for entities, aliases, components, certifications, sources, relationships, evidence, watchlist items, and FTS5 search.
- CSV and JSON claim import with an editable human review queue.
- Store-enforced import validation with accepted writes in a single SQLite transaction and no partial writes on invalid drafts.
- Duplicate entity candidate detection and merge from the import review screen.
- Node inspector with parent/issuer linkage, a compact ticker research trail, company evidence sorted by source strength, selected-company research-card export, edge inspector with selected-relationship evidence-card export, source-quality evidence panel, full company directory, dedicated public-issuer research list with CSV/Markdown export, component bottleneck lens, regional exposure lens, component taxonomy, watchlist notes, watchlist action queue, watchlist research-card export, and evidence-backed graph export.
- Home research radar that surfaces the top issuer, bottleneck, regional, watchlist, and data-quality signals from the current local atlas state.
- Optional manually entered market-cap metadata, component-category filtering, qualified-source filtering, range filtering, deterministic research scores, and evidence-signal labels for public-equity research lists; the app does not fetch or calculate live financial metrics.
- Combined bundled seed coverage currently loads 979 company entities, 249 market-linked company exposures, 2,492 component categories, 30,363 relationships, 30,362 evidence rows, and 1,084 source records before user imports.
- Relationship pathfinder with searchable endpoint controls, edge confidence, inline source citations/evidence notes, and Markdown path source-trail export; path searches build a focused local graph from the selected endpoints, so useful paths can be found even when the visible canvas is searched, filtered, or capped.
- Deterministic confidence scoring.
- Public ANS Online Buyers Guide seed with 640 supplier profiles, 638 unique company entities after duplicate-name collapse, 2,452 product/service categories, and 29,614 directory-listed capability edges; the Home and Companies views show full catalog counts separately from the default graph canvas slice.
- SEC public company ticker/exchange enrichment for 232 market rows: 181 direct issuer matches plus 51 review-needed public-parent exposure leads, modeled as source-backed metadata rather than live financial data.
- NRC vendor QA inspection seed with 25 official inspection-report rows for suppliers, facilities, QA/Part 21 scopes, and regulator-backed `inspected_by` evidence.
- ASME Certificate Holder Search seed with 402 active nuclear `N`, `N3`, `NPT`, `NS`, and `NV` certificate records, five certification nodes, and standards-body-backed `certified_for` evidence.
- ASME NQA-1 certification-program seed with an official standards-body source and a distinct NQA-1 Quality Program Certificate node.
- Reactor project/design seed for Vogtle Units 3 and 4/AP1000, Sizewell C/EPR, Darlington SMR/BWRX-300, and Kemmerer Unit 1/Natrium, enabling source-backed paths such as Doosan Enerbility to AP1000, Aecon to BWRX-300, and TerraPower to Natrium.
- NEI Supply Chain Map seed with 36 new-nuclear component-map rows for nuclear island, turbine island, balance-of-plant, and construction/service component navigation.
- IAEA PRIS seed with official United States reactor-statistics references for Vogtle Units 3 and 4 project context.
- Synthetic demo dataset clearly marked as demo data.
- Research brief export for offline daily review, combining radar signals, public issuer leads, bottleneck components, regional concentrations, and watchlist follow-ups.
- XCTest coverage for IDs, URL normalization, CSV/JSON parsing, categorized search, source adapter contracts, entity resolution, scoring, BFS pathfinding with source-trail loading and export, migrations, evidence validation, import atomicity, watchlist persistence and action queues, selected research cards, relationship evidence cards, public issuer list export, research brief export, and JSON/CSV/GraphML graph export.

## Build and run

```sh
swift build
swift run NuclearSupplyAtlas
```

Create a local macOS app bundle:

```sh
sh scripts/build-app.sh
Build/NuclearSupplyAtlas.app/Contents/MacOS/NuclearSupplyAtlas
```

Run tests:

```sh
swift test
```

Open or build from Xcode:

```sh
open NuclearSupplyAtlas.xcodeproj
xcodebuild -project NuclearSupplyAtlas.xcodeproj -scheme NuclearSupplyAtlas -configuration Debug build
```

The checked-in Xcode project is a thin wrapper around Swift Package Manager and `scripts/build-app.sh`; `Package.swift` remains the source of truth for targets and dependencies.

The app stores its default database at:

```text
~/Library/Application Support/Nuclear Supply Atlas/atlas.sqlite
```

## Data policy

Only public, redistributable, source-backed metadata belongs in this repository. The checked-in public seed lives under [data/public](data/public) as ANS Buyers Guide company, category, relationship, manifest, SEC ticker-match and exposure, NRC vendor-inspection, ASME certificate, ASME NQA-1 certification-program, reactor project, NEI component-map, IAEA PRIS project-reference, and saved-source metadata files.

- Do not add paid database content.
- Do not add leaked procurement data, private audit files, restricted files, or export-controlled technical details.
- Do not bundle source documents unless their license clearly allows redistribution.
- Store source metadata as title, publisher, author, publication date, access date, URL, accession number, license note, and short evidence quote.
- Every non-demo relationship must have at least one evidence row.
- Inferred relationships must use `likely_related_to` and should be hidden by default.

Application code is MIT licensed. Hand-created structured public facts and metadata are CC BY 4.0 licensed under [data/LICENSE.md](data/LICENSE.md), documented in [docs/contribution-guide.md](docs/contribution-guide.md).
Source quality rules are documented in [docs/source-quality-guide.md](docs/source-quality-guide.md), and a reusable CSV claim template lives at [data/templates/claim_drafts_template.csv](data/templates/claim_drafts_template.csv).

## Import format

The app accepts local CSV and JSON claim drafts. A simple CSV import can use:

```csv
subject_name,predicate,object_name,component_name,source_title,source_url,publisher,evidence_type,quote,confidence_score
Demo Pump Analytics,supplies_component,,Reactor coolant pump,Sample local CSV import,https://example.invalid/local-import,Nuclear Supply Atlas demo dataset,industry_directory,Synthetic row.,52
```

Imported claims are reviewed before database writes.

## Project layout

```text
Sources/App              macOS app entry point
Sources/CoreModels       domain models and enums
Sources/GraphStore       GRDB migrations, repositories, demo/public seeds, import/export persistence
Sources/GraphEngine      graph snapshot, filters, force layout, pathfinding
Sources/ImportPipeline   CSV/JSON imports, claim normalization, review queue
Sources/DataSources      local source adapters and future fetcher interfaces
Sources/Scoring          confidence and source quality scoring
Sources/Views            SwiftUI screens and graph canvas
Sources/Utilities        deterministic IDs, URL normalization, CSV parsing, date parsing
Tests                    unit and integration tests
data                     demo and public seed packages, schemas, dictionaries, import templates
docs                     product spec, technical spec, data model, source policy, scoring, audit, contribution guide
.github                  pull request template
```
