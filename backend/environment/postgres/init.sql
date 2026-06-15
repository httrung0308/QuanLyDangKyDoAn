-- Enable required extensions on first DB init.
-- Flyway will manage actual schema (db/migration/V*__*.sql).
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
