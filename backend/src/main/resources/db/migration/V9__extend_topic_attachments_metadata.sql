ALTER TABLE topic_attachments
    ADD COLUMN storage_path TEXT,
    ADD COLUMN file_type TEXT,
    ADD COLUMN size_bytes BIGINT,
    ADD COLUMN uploaded_by TEXT REFERENCES users(id),
    ADD CONSTRAINT uk_topic_attachments_storage_path UNIQUE (storage_path);
