CREATE TABLE group_documents (
    id               UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id         UUID      NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    name             TEXT      NOT NULL,
    download_url     TEXT      NOT NULL,
    storage_path     TEXT      NOT NULL,
    file_type        TEXT      NOT NULL,
    size_bytes       BIGINT    NOT NULL,
    uploaded_by      TEXT      NOT NULL REFERENCES users(id),
    uploaded_by_name TEXT,
    created_at       TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_group_documents_storage_path UNIQUE (storage_path),
    CONSTRAINT chk_group_documents_size CHECK (size_bytes > 0)
);

CREATE INDEX idx_group_documents_group ON group_documents (group_id, created_at DESC);
CREATE INDEX idx_group_documents_uploaded_by ON group_documents (uploaded_by);
