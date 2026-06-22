# Data Sources

Nuclear Supply Atlas is public-data only.

Allowed source categories:

- regulator records and inspection reports,
- public filings,
- standards-body certification records,
- open supplier directories,
- company public websites and press releases,
- public reactor/project databases,
- contributor-created local notes clearly marked as user notes.

Excluded source categories:

- paid databases,
- private audit files,
- leaked procurement documents,
- restricted or export-controlled technical details,
- copyrighted source documents without redistribution permission,
- automated scraping that has not been reviewed for terms and access patterns.

v0.1 supports local CSV and JSON files. NRC, SEC EDGAR, ASME, and ANS adapters are present as explicit interfaces or local-file stubs, but automated scraping is intentionally out of scope.

The default database includes a public starter seed from the ANS Online Buyers Guide, mirrored in `data/public/ans_buyers_guide_companies.csv`. These rows are open supplier-directory metadata and use the `listed_capability` predicate. They prove that an entity appeared in the directory; they do not, by themselves, prove a direct contract, qualified supplier status, reactor-project participation, or current revenue exposure.

Source records should include title, source type, publisher, author when known, publication date when known, access date, URL or accession number, license note, and trust level.

Detailed source hierarchy and evidence handling rules live in [source-quality-guide.md](source-quality-guide.md).
