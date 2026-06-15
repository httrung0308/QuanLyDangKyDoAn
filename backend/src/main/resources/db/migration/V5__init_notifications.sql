-- Phase 06 module: notifications feed (FCM push handled runtime only, no DB footprint).

CREATE TABLE notifications (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         TEXT        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type            TEXT        NOT NULL,
    title           TEXT        NOT NULL,
    body            TEXT        NOT NULL,
    reference_id    UUID,
    reference_type  TEXT,
    is_read         BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP   NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_read
    ON notifications (user_id, is_read, created_at DESC);

CREATE INDEX idx_notifications_user_created
    ON notifications (user_id, created_at DESC);
