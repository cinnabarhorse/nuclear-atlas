# Nuclear Supply Atlas Product Spec

Nuclear Supply Atlas is a local-first native macOS research app for mapping the nuclear supply chain as an evidence-backed graph. It is designed for investors and analysts who need to understand how companies, subsidiaries, facilities, reactor projects, reactor designs, component categories, certifications, source documents, and public securities connect.

The app answers four questions:

- Who is in the nuclear supply chain?
- What do they supply or support?
- Who are they connected to?
- What public evidence supports each relationship?

The product is not a stock screener and does not make investment recommendations. It separates direct public evidence, qualified capability, weak inference, and unsupported demo records through visible confidence tiers and source trails.

## Core Principles

- Evidence first: every non-demo relationship must have visible evidence.
- Public data only: no paid datasets, private audit files, leaked procurement data, or restricted documents.
- Confidence over certainty: capability signals and direct supplier relationships are represented differently.
- Local first: user notes, imports, watchlists, and research cards live on the Mac by default.
- Investor aware: public status, ticker, exchange, bottleneck score, exposure notes, open questions, and watchlist context help research without becoming recommendations.
- Open contribution model: structured public facts require source metadata and review.

## Primary Workflows

1. Explore a company profile with public/private status, ticker, exchange, country, exposure notes, components, certifications, partners, projects, evidence, and nearby graph context.
2. Trace a supply path between two graph nodes with confidence-scored edges.
3. Find public companies with evidence-backed nuclear exposure above the current confidence threshold in a full ranked issuer list that can be exported for offline research.
4. Review imported CSV or JSON claims as editable drafts before writing to SQLite.
5. Build a local watchlist with notes, tags, open questions, and exportable research cards.
6. Export a selected company or selected relationship as a source-backed Markdown card without first adding it to the watchlist.

## v0.1 Scope

Must have:

- Native macOS SwiftUI app.
- Local SQLite graph store using GRDB.
- Manual CSV and JSON import.
- Synthetic demo dataset.
- Graph view with pan, zoom, search, select, and filters.
- Company profile sidebar.
- Evidence panel for selected edges.
- Deterministic confidence scoring engine.
- Component taxonomy view.
- Watchlist and local notes.
- Selected graph export to JSON and CSV.
- Public issuer research-list export to CSV and Markdown.
- README explaining public data rules.

Should have:

- Relationship pathfinder.
- Source quality labels.
- Import review queue.
- Duplicate entity merge tool.
- Basic public/private company flag.
- Public equity research list for discovery, not recommendations.
- Watchlist research-card export.
- Selected company and selected relationship research-card export.

Out of scope for v0.1:

- Automated scraping of every public source.
- Live stock prices or market data.
- Paid datasets.
- Real-time procurement monitoring.
- LLM extraction pipeline.
- Cloud sync, user accounts, analytics, or recommendation outputs.
