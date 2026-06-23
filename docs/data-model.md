# Data Model

The app models the nuclear supply chain as nodes, edges, source documents, and evidence rows.

## Nodes

Supported node types include companies, subsidiaries, facilities, reactor projects, reactor designs, component categories, certifications, source documents, public securities, and countries or regions.

Entity IDs are deterministic text IDs such as `company:atlas-forge-works`. Tickers are not used as entity IDs because tickers can change.

Investor-facing entity metadata can include public status, ticker, exchange, exposure notes, bottleneck score, evidence strength, component criticality, investability note, open questions, and optional `manual_market_cap_usd`. Market-cap values are manual/imported public metadata only; the app does not calculate or fetch live valuation data.

## Relationships

Relationship predicates include:

- `supplies_to`
- `contracted_by`
- `certified_for`
- `listed_capability`
- `inspected_by`
- `owns`
- `operates`
- `supplies_component`
- `participates_in_project`
- `uses_reactor_design`
- `mentions`
- `likely_related_to`

Direct relationships and inferred relationships are separate. Inferred edges should use `likely_related_to` and are hidden by default in the graph UI.

Supplier-directory rows use `listed_capability`. Treat them as evidence that a company appears in an open directory category, not as evidence of a direct supply contract or formal qualification. Stronger claims should be modeled with more specific predicates such as `supplies_component`, `certified_for`, `contracted_by`, or `participates_in_project` and backed by matching public evidence.

## Evidence

Every non-demo relationship must have at least one evidence row. Evidence rows link a relationship to a source and can include a short quote, page number, section title, evidence type, and confidence delta. Company profiles roll evidence up across nearby relationships and sort it by source trust, relationship confidence, and recency.

Demo rows may omit evidence only when they are explicitly scoped as `demo` and visually treated as unsupported.

## Validation

The local store validator checks the data policy invariants used by imports and contributions: non-demo evidence coverage, required source fields, normalized URLs, stable entity IDs that are not tickers, component/certification relationship targets, inferred-link confidence limits, confidence score range, and score-to-tier consistency.

## Search

The SQLite store builds an FTS5 `entity_search` table from entity names, aliases, descriptions, tickers, components, source titles, and watchlist notes.

The sidebar exposes categorized local search results for companies, projects and reactor designs, components, certifications, source documents, watchlist notes, and other entities. Source and evidence text also participates in graph filtering so a source title or evidence quote can narrow the visible graph.

## Export

Selected graph export writes a JSON package plus CSV files. The package includes the rendered graph snapshot, selected relationships, evidence rows, and source documents. The CSV export includes `nodes.csv`, `edges.csv`, `relationships.csv`, `evidence.csv`, and `sources.csv` so an exported graph preserves the public evidence trail behind each selected relationship.

Selected company export writes a Markdown research card with public status, ticker/exchange, country, manual market-cap metadata, thesis/open-question text, component exposure, partner/project relationships, recent evidence, and tags. Selected relationship export writes a Markdown evidence card with the relationship predicate, scope, confidence tier, review status, first/last-seen metadata, and source-level evidence details. Public issuer research-list export writes the currently filtered issuer candidates to CSV and Markdown with rank, ticker, exchange, research score, evidence counts, qualified-source counts, component exposure, ranking signals, notes, and open questions.
