CREATE INDEX IF NOT EXISTS idx_registrations_course_status
    ON registrations(course_id, status);
