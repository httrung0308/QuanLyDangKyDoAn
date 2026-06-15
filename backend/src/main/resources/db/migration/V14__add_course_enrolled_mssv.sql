ALTER TABLE courses ADD COLUMN enrolled_mssv TEXT[] NOT NULL DEFAULT '{}';

CREATE INDEX idx_courses_enrolled_mssv ON courses USING GIN (enrolled_mssv);
