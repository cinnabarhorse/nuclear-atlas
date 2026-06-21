# Data Contribution Guide

Use CSV or JSON rows that match the public data package format.

## Required files

- `entities.csv`
- `relationships.csv`
- `evidence.csv`
- `sources.csv`
- `components.csv` when component categories are referenced

## Minimum relationship contribution

1. Add or reference a stable entity ID.
2. Add the relationship with a supported predicate.
3. Add a source row with title, publisher, source type, access date, and URL or accession number when available.
4. Add an evidence row linking the relationship to the source.
5. Use `likely_related_to` for inferred links.
6. Mark demo rows as `relationship_scope=demo`.

## Source quality

Prefer regulator, standards body, filing, and named contract sources over self-published capability pages. Directory listings and certifications prove capability, not necessarily a named customer or project relationship.

## Review

The app imports claims into a review queue first. Reviewers can accept, reject, or edit drafts before they write to SQLite.
