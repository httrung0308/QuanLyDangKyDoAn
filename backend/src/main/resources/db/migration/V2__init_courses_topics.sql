-- Phase 03 modules: course + topic.
-- Conventions follow V1__init_users.sql (lowercase status/role, TIMESTAMP timestamps).

-- =====================================================================
-- courses
-- =====================================================================
CREATE TABLE courses (
    id                   UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    name                 TEXT         NOT NULL,
    code                 TEXT         NOT NULL,
    semester             TEXT         NOT NULL,
    academic_year        TEXT         NOT NULL,
    min_group_size       INT          NOT NULL DEFAULT 2,
    max_group_size       INT          NOT NULL DEFAULT 5,
    allow_custom_topic   BOOLEAN      NOT NULL DEFAULT FALSE,
    enrolled_classes     TEXT[]       NOT NULL DEFAULT '{}',
    status               TEXT         NOT NULL DEFAULT 'active',
    created_at           TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMP    NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_courses_code_semester_year UNIQUE (code, semester, academic_year),
    CONSTRAINT chk_courses_status CHECK (status IN ('active', 'archived')),
    CONSTRAINT chk_courses_group_size CHECK (min_group_size >= 1 AND max_group_size >= min_group_size)
);

CREATE INDEX idx_courses_semester_year_status ON courses (semester, academic_year, status);

-- M:N: course can have many lecturers; lecturer can teach many courses.
CREATE TABLE course_lecturers (
    course_id    UUID  NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    lecturer_id  TEXT  NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (course_id, lecturer_id)
);

CREATE INDEX idx_course_lecturers_lecturer ON course_lecturers (lecturer_id);

-- =====================================================================
-- topics
-- =====================================================================
CREATE TABLE topics (
    id                 UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id          UUID        NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    title              TEXT        NOT NULL,
    description        TEXT,
    technologies       JSONB       NOT NULL DEFAULT '[]'::jsonb,
    difficulty         TEXT        NOT NULL,
    max_groups         INT         NOT NULL DEFAULT 1,
    current_groups     INT         NOT NULL DEFAULT 0,
    lecturer_id        TEXT        NOT NULL REFERENCES users(id),
    is_custom          BOOLEAN     NOT NULL DEFAULT FALSE,
    proposed_by        TEXT        REFERENCES users(id),
    status             TEXT        NOT NULL DEFAULT 'approved',
    rejection_reason   TEXT,
    created_at         TIMESTAMP   NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMP   NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_topics_difficulty CHECK (difficulty IN ('easy', 'medium', 'hard')),
    CONSTRAINT chk_topics_status     CHECK (status IN ('approved', 'pending', 'rejected')),
    CONSTRAINT chk_topics_max_groups CHECK (max_groups >= 1),
    CONSTRAINT chk_topics_current_le_max CHECK (current_groups >= 0 AND current_groups <= max_groups)
);

CREATE INDEX idx_topics_course_status   ON topics (course_id, status);
CREATE INDEX idx_topics_lecturer        ON topics (lecturer_id);
CREATE INDEX idx_topics_proposed_by     ON topics (proposed_by);

CREATE TABLE topic_attachments (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    topic_id     UUID        NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    url          TEXT        NOT NULL,
    file_name    TEXT,
    uploaded_at  TIMESTAMP   NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_topic_attachments_topic ON topic_attachments (topic_id);
