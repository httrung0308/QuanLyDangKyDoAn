-- Phase 04 modules: groups, group_members, join_requests, registrations.
-- Requires pgcrypto for gen_random_uuid() — ensured via CREATE EXTENSION.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================================
-- groups
-- =====================================================================
CREATE TABLE groups (
    id          UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    name        TEXT      NOT NULL,
    course_id   UUID      NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    leader_id   TEXT      NOT NULL REFERENCES users(id),
    invite_code TEXT      NOT NULL,
    status      TEXT      NOT NULL DEFAULT 'forming',
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_groups_course_invite UNIQUE (course_id, invite_code),
    CONSTRAINT chk_groups_status CHECK (status IN ('forming', 'registered', 'completed', 'archived'))
);

CREATE INDEX idx_groups_course  ON groups (course_id);
CREATE INDEX idx_groups_leader  ON groups (leader_id);
CREATE INDEX idx_groups_invite  ON groups (invite_code);

-- =====================================================================
-- group_members
-- =====================================================================
CREATE TABLE group_members (
    group_id   UUID      NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id    TEXT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role       TEXT      NOT NULL DEFAULT 'member',
    joined_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    PRIMARY KEY (group_id, user_id),
    CONSTRAINT chk_group_members_role CHECK (role IN ('leader', 'member'))
);

CREATE INDEX idx_group_members_user  ON group_members (user_id);

-- 1 user can only be in one group per course (enforced via service + unique index on user_id)
-- The unique index below ensures no duplicate user_id in group_members table
CREATE UNIQUE INDEX idx_group_members_user_id ON group_members (user_id);

-- =====================================================================
-- join_requests
-- =====================================================================
CREATE TABLE join_requests (
    id           UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id     UUID      NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id      TEXT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status       TEXT      NOT NULL DEFAULT 'pending',
    requested_at TIMESTAMP NOT NULL DEFAULT NOW(),
    responded_at TIMESTAMP,
    CONSTRAINT chk_join_requests_status CHECK (status IN ('pending', 'approved', 'rejected')),
    CONSTRAINT uk_join_requests_group_user UNIQUE (group_id, user_id)
);

CREATE INDEX idx_join_requests_group  ON join_requests (group_id);
CREATE INDEX idx_join_requests_user   ON join_requests (user_id);
CREATE INDEX idx_join_requests_status ON join_requests (status);
-- Partial unique index for pending requests only (enforced via service layer + this index)
CREATE UNIQUE INDEX idx_join_requests_pending ON join_requests (group_id, user_id) WHERE status = 'pending';

-- =====================================================================
-- registrations
-- =====================================================================
CREATE TABLE registrations (
    id               UUID      PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id         UUID      NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    topic_id         UUID      NOT NULL REFERENCES topics(id),
    course_id        UUID      NOT NULL REFERENCES courses(id),
    status           TEXT      NOT NULL DEFAULT 'pending',
    rejection_reason TEXT,
    reviewed_by      TEXT      REFERENCES users(id),
    submitted_at     TIMESTAMP NOT NULL DEFAULT NOW(),
    reviewed_at      TIMESTAMP,
    CONSTRAINT chk_registrations_status CHECK (status IN ('pending', 'approved', 'rejected'))
);

CREATE INDEX idx_registrations_topic  ON registrations (topic_id);
CREATE INDEX idx_registrations_group  ON registrations (group_id);
CREATE INDEX idx_registrations_status ON registrations (status);
