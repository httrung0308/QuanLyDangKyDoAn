-- Phase 05 modules: tasks, task_assignees, peer_reviews, friendships.

-- =====================================================================
-- tasks
-- =====================================================================
CREATE TABLE tasks (
    id          UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id    UUID      NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    title       TEXT      NOT NULL,
    description TEXT,
    status      TEXT      NOT NULL DEFAULT 'todo',
    priority    TEXT      NOT NULL DEFAULT 'medium',
    due_date    TIMESTAMP,
    created_by  TEXT      NOT NULL REFERENCES users(id),
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_tasks_status   CHECK (status   IN ('todo', 'doing', 'done', 'cancelled')),
    CONSTRAINT chk_tasks_priority CHECK (priority IN ('low', 'medium', 'high'))
);

CREATE INDEX idx_tasks_group_status ON tasks (group_id, status);
CREATE INDEX idx_tasks_created_by   ON tasks (created_by);

-- =====================================================================
-- task_assignees
-- =====================================================================
CREATE TABLE task_assignees (
    task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (task_id, user_id)
);

CREATE INDEX idx_task_assignees_user ON task_assignees (user_id);

-- =====================================================================
-- peer_reviews
-- =====================================================================
CREATE TABLE peer_reviews (
    id            UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id      UUID      NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    course_id     UUID      NOT NULL REFERENCES courses(id),
    reviewer_id   TEXT      NOT NULL REFERENCES users(id),
    reviewee_id   TEXT      NOT NULL REFERENCES users(id),
    contribution  SMALLINT  NOT NULL,
    cooperation   SMALLINT  NOT NULL,
    punctuality   SMALLINT  NOT NULL,
    comment       TEXT,
    is_anonymous  BOOLEAN   NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_peer_reviews_group_reviewer_reviewee UNIQUE (group_id, reviewer_id, reviewee_id),
    CONSTRAINT chk_peer_reviews_not_self       CHECK (reviewer_id <> reviewee_id),
    CONSTRAINT chk_peer_reviews_contribution   CHECK (contribution BETWEEN 1 AND 5),
    CONSTRAINT chk_peer_reviews_cooperation    CHECK (cooperation  BETWEEN 1 AND 5),
    CONSTRAINT chk_peer_reviews_punctuality    CHECK (punctuality  BETWEEN 1 AND 5)
);

CREATE INDEX idx_peer_reviews_group    ON peer_reviews (group_id);
CREATE INDEX idx_peer_reviews_reviewee ON peer_reviews (reviewee_id);

-- =====================================================================
-- friendships
-- =====================================================================
CREATE TABLE friendships (
    id           UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id    TEXT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    receiver_id  TEXT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status       TEXT      NOT NULL DEFAULT 'pending',
    created_at   TIMESTAMP NOT NULL DEFAULT NOW(),
    accepted_at  TIMESTAMP,
    CONSTRAINT uk_friendships_pair         UNIQUE (sender_id, receiver_id),
    CONSTRAINT chk_friendships_not_self    CHECK (sender_id <> receiver_id),
    CONSTRAINT chk_friendships_status      CHECK (status IN ('pending', 'accepted', 'rejected'))
);

CREATE INDEX idx_friendships_sender   ON friendships (sender_id, status);
CREATE INDEX idx_friendships_receiver ON friendships (receiver_id, status);
