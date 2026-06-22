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

v0.2 supports local CSV, JSON, saved HTML, saved PDF, and plain text files. Manual ASME and ANS adapters parse local claim CSVs, the NRC vendor inspection adapter parses local inspection CSV metadata, the SEC EDGAR adapter parses local `company_tickers_exchange.json` metadata into reviewable ticker claims, and the local saved-document adapter turns saved public HTML/PDF/text metadata into source-document `mentions` drafts for human review. Automated scraping is intentionally out of scope.

The default database includes a public seed from the ANS Online Buyers Guide, mirrored under `data/public` as companies, categories, company-category relationships, and a manifest. The checked-in seed contains 640 supplier profiles, 638 unique company entities after duplicate-name collapse, 2,452 product/service categories, and 29,614 `listed_capability` relationships.

These rows are open supplier-directory metadata. They prove that an entity appeared in a public directory category; they do not, by themselves, prove a direct contract, qualified supplier status, reactor-project participation, current revenue exposure, or current product availability.

The default database also includes an SEC company ticker/exchange enrichment file with 232 market rows: 181 direct issuer matches plus 51 review-needed public-parent exposure leads. Direct rows come from `https://www.sec.gov/files/company_tickers_exchange.json` and add public status, ticker, exchange, security nodes, and SEC-backed metadata evidence. Some direct rows are broader nuclear fuel, uranium, isotope, utility, engineering, defense, construction, industrial-component, materials, and MRO/distribution issuer research seeds, so ticker metadata should not be treated as proof of a nuclear supply relationship. Exposure rows add weaker source-backed paths from public issuers to named supplier or certificate-holder entities when the bundled data carries the relevant parent or brand name. They are research leads, not legal ownership proof. These rows do not include live prices, calculated market caps, valuation metrics, or investment recommendations.

The default database now includes a curated NRC vendor QA inspection seed mirrored in `data/public/nrc_vendor_inspection_reports.csv`. These rows use official NRC vendor inspection report URLs and accession numbers to add `inspected_by` relationships and `regulatory_inspection` evidence. They prove that the NRC published an inspection report for the named supplier or facility and scope; they do not prove a purchase order, customer relationship, formal qualification status, current availability, or current revenue exposure.

The default database also includes an ASME Certificate Holder Search seed mirrored in `data/public/asme_nuclear_certificates.csv`. These rows use public ASME certificate-holder metadata for active nuclear `N`, `N3`, `NPT`, `NS`, and `NV` certificate records to add `certified_for` relationships and `certification_record` evidence. They prove that ASME listed an active certificate record for the named holder and certificate type on the access date; they do not prove a purchase order, customer relationship, current product availability, reactor-project participation, or current revenue exposure.

The default database includes an ASME NQA-1 certification-program source seed mirrored in `data/public/asme_nqa1_certification_program.csv`. This row uses ASME public program metadata to add a distinct NQA-1 Quality Program Certificate node and source-backed `mentions` evidence. It proves the app recognizes the NQA-1 certification program as a standards-body certification context; it does not identify current certificate holders or prove that a supplier has NQA-1 certification.

The default database includes an initial reactor project/design seed mirrored in `data/public/reactor_project_relationships.csv`. These rows use public DOE, Southern Nuclear, Georgia Power, Bechtel, Sizewell C, Ontario Power Generation, and TerraPower metadata to connect Vogtle Units 3 and 4/AP1000, Sizewell C/EPR, Darlington SMR/BWRX-300, Kemmerer Unit 1/Natrium, and named project participants. They prove that public sources name the project, design, and participants for the cited context; they do not prove full procurement scope, current backlog, revenue exposure, or every subcontractor on the project.

The default database includes an NEI component-map seed mirrored in `data/public/nei_component_map.csv`. These rows use the Nuclear Energy Institute "Supply Chain Map - New Nuclear Components" public PDF metadata to add source-backed component taxonomy relationships for new nuclear component navigation. They prove that the app bundled a research taxonomy from the cited source; they do not prove a supplier qualification, component availability, contract award, or investable exposure.

The default database includes an IAEA PRIS project-reference seed mirrored in `data/public/iaea_pris_project_references.csv`. These rows use official IAEA PRIS United States country reactor statistics to add source-backed references for Vogtle Units 3 and 4. They prove PRIS reactor status and capacity context for those project nodes on the access date; they do not identify suppliers, owners, contracts, or public-company revenue exposure.

Source records should include title, source type, publisher, author when known, publication date when known, access date, URL or accession number, license note, and trust level.

Detailed source hierarchy and evidence handling rules live in [source-quality-guide.md](source-quality-guide.md).
