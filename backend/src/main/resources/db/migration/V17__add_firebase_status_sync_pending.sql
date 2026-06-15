CREATE TABLE firebase_status_sync_pending (
    id                UUID      PRIMARY KEY,
    uid               TEXT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    desired_disabled  BOOLEAN   NOT NULL,
    failure_reason    TEXT,
    created_at        TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_firebase_status_sync_pending_created
    ON firebase_status_sync_pending (created_at);
