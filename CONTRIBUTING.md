# Contributing

Nuclear Supply Atlas accepts application improvements and structured public data contributions.

## Data contribution rules

Every relationship must include:

- stable deterministic IDs,
- a relationship predicate,
- a confidence score that can be reproduced from evidence,
- at least one source row for non-demo data,
- at least one evidence row linked to the relationship and source,
- source URL or accession metadata when available,
- access date.

Do not contribute paid, private, leaked, restricted, or export-controlled information.

## Pull request checklist

- [ ] App builds with `swift build`.
- [ ] Tests pass with `swift test`.
- [ ] Non-demo relationships have evidence rows.
- [ ] Source records include title, publisher, source type, and access date.
- [ ] Inferred relationships use `likely_related_to`.
- [ ] No investment recommendation, price target, or buy/sell language was added.
- [ ] New structured data rows are compatible with `data/schemas/open-nuclear-supply-v0.schema.json`.

Use `.github/PULL_REQUEST_TEMPLATE.md` for GitHub PRs and `data/templates/claim_drafts_template.csv` when preparing local claim imports. See `docs/source-quality-guide.md` for source hierarchy and evidence rules.

## License split

Application source code is MIT licensed. Contributor-created structured facts and metadata in `data/` are CC BY 4.0 licensed under `data/LICENSE.md`. Do not copy text or source documents into the repo unless redistribution is clearly allowed.
