-- Phase 02 module: users (Firebase uid as PK).
CREATE TABLE users (
    id              TEXT        PRIMARY KEY,
    email           TEXT        NOT NULL UNIQUE,
    display_name    TEXT,
    role            TEXT        NOT NULL,
    mssv            TEXT        UNIQUE,
    dob             DATE,
    faculty         TEXT,
    class_name      TEXT,
    academic_year   TEXT,
    phone           TEXT,
    avatar_url      TEXT,
    is_active       BOOLEAN     NOT NULL DEFAULT TRUE,
    must_change_password BOOLEAN NOT NULL DEFAULT FALSE,
    fcm_token       TEXT,
    created_at      TIMESTAMP   NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP   NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_users_role CHECK (role IN ('student', 'lecturer', 'admin'))
);

CREATE INDEX idx_users_email ON users (email);
CREATE INDEX idx_users_mssv  ON users (mssv);
CREATE INDEX idx_users_role  ON users (role);
