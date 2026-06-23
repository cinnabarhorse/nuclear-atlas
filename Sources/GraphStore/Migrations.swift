import Foundation
import GRDB

public enum Migrations {
    public static func makeMigrator() -> DatabaseMigrator {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1_initial_schema") { db in
            try db.execute(sql: """
            PRAGMA foreign_keys = ON;

            CREATE TABLE entities (
              id TEXT PRIMARY KEY,
              canonical_name TEXT NOT NULL,
              entity_type TEXT NOT NULL,
              country_code TEXT,
              website_url TEXT,
              public_status TEXT NOT NULL DEFAULT 'unknown',
              ticker TEXT,
              exchange TEXT,
              parent_entity_id TEXT REFERENCES entities(id),
              description TEXT,
              nuclear_exposure_note TEXT,
              bottleneck_score INTEGER,
              evidence_strength INTEGER,
              component_criticality INTEGER,
              investability_note TEXT,
              open_questions TEXT,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL
            );

            CREATE TABLE components (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              parent_component_id TEXT REFERENCES components(id),
              system_area TEXT,
              description TEXT
            );

            CREATE TABLE certifications (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              issuer TEXT,
              description TEXT,
              source_url TEXT
            );

            CREATE TABLE sources (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              source_type TEXT NOT NULL,
              publisher TEXT NOT NULL,
              author TEXT,
              publication_date TEXT,
              access_date TEXT NOT NULL,
              url TEXT,
              accession_number TEXT,
              license_note TEXT,
              archive_path TEXT,
              trust_level INTEGER NOT NULL DEFAULT 50
            );

            CREATE TABLE entity_aliases (
              id TEXT PRIMARY KEY,
              entity_id TEXT NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
              alias TEXT NOT NULL,
              source_id TEXT REFERENCES sources(id),
              UNIQUE(entity_id, alias)
            );

            CREATE TABLE relationships (
              id TEXT PRIMARY KEY,
              subject_entity_id TEXT NOT NULL REFERENCES entities(id),
              predicate TEXT NOT NULL,
              object_entity_id TEXT REFERENCES entities(id),
              object_component_id TEXT REFERENCES components(id),
              object_certification_id TEXT REFERENCES certifications(id),
              object_text TEXT,
              relationship_scope TEXT,
              confidence_score INTEGER NOT NULL,
              confidence_tier TEXT NOT NULL,
              review_status TEXT NOT NULL DEFAULT 'unreviewed',
              first_seen_date TEXT,
              last_seen_date TEXT,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL
            );

            CREATE TABLE evidence (
              id TEXT PRIMARY KEY,
              relationship_id TEXT NOT NULL REFERENCES relationships(id) ON DELETE CASCADE,
              source_id TEXT NOT NULL REFERENCES sources(id),
              evidence_type TEXT NOT NULL,
              quote TEXT,
              page_number INTEGER,
              section_title TEXT,
              confidence_delta INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL
            );

            CREATE TABLE watchlist_items (
              id TEXT PRIMARY KEY,
              entity_id TEXT NOT NULL REFERENCES entities(id) ON DELETE CASCADE,
              thesis_note TEXT NOT NULL DEFAULT '',
              open_questions TEXT NOT NULL DEFAULT '',
              user_tags TEXT NOT NULL DEFAULT '',
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL
            );

            CREATE VIRTUAL TABLE entity_search USING fts5(
              entity_id UNINDEXED,
              canonical_name,
              aliases,
              description,
              components,
              ticker,
              source_titles,
              notes,
              tokenize='porter unicode61'
            );

            CREATE INDEX idx_entities_type ON entities(entity_type);
            CREATE INDEX idx_entities_public_status ON entities(public_status);
            CREATE INDEX idx_relationships_subject ON relationships(subject_entity_id);
            CREATE INDEX idx_relationships_object_entity ON relationships(object_entity_id);
            CREATE INDEX idx_relationships_object_component ON relationships(object_component_id);
            CREATE INDEX idx_relationships_predicate ON relationships(predicate);
            CREATE INDEX idx_relationships_confidence ON relationships(confidence_score);
            CREATE INDEX idx_evidence_relationship ON evidence(relationship_id);
            CREATE INDEX idx_watchlist_entity ON watchlist_items(entity_id);
            """)
        }

        migrator.registerMigration("v2_manual_market_cap") { db in
            try db.execute(sql: """
            ALTER TABLE entities ADD COLUMN manual_market_cap_usd INTEGER;
            CREATE INDEX idx_entities_manual_market_cap ON entities(manual_market_cap_usd);
            """)
        }

        return migrator
    }
}
