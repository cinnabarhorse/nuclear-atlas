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

The default database includes a public seed from the ANS Online Buyers Guide, mirrored under `data/public` as companies, categories, company-category relationships, and a manifest. The checked-in seed contains 640 supplier profiles, 638 unique company entities after duplicate-name collapse, 2,452 product/service categories, and 29,614 `listed_capability` relationships.

These rows are open supplier-directory metadata. They prove that an entity appeared in a public directory category; they do not, by themselves, prove a direct contract, qualified supplier status, reactor-project participation, current revenue exposure, or current product availability.

The default database also includes a small SEC company ticker/exchange enrichment file for direct ANS supplier matches. These rows come from `https://www.sec.gov/files/company_tickers_exchange.json` and add public status, ticker, exchange, security nodes, and SEC-backed metadata evidence. They do not include live prices, calculated market caps, valuation metrics, or investment recommendations.

Source records should include title, source type, publisher, author when known, publication date when known, access date, URL or accession number, license note, and trust level.

Detailed source hierarchy and evidence handling rules live in [source-quality-guide.md](source-quality-guide.md).
