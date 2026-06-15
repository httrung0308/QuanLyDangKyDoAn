ALTER TABLE courses ADD COLUMN faculty TEXT NOT NULL DEFAULT '';

CREATE INDEX idx_courses_faculty ON courses (faculty);
