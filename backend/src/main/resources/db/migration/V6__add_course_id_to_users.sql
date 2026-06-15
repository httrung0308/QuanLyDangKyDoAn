-- BC-7: add course_id column and is_roster column to users table for course-scoped roster
ALTER TABLE users ADD COLUMN is_roster BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN course_id UUID;

CREATE INDEX idx_users_course_id ON users (course_id);

-- BC-7: allow one student to join one group per course instead of one group globally.
ALTER TABLE group_members ADD COLUMN course_id UUID;
UPDATE group_members gm
SET course_id = g.course_id
FROM groups g
WHERE g.id = gm.group_id;
ALTER TABLE group_members ALTER COLUMN course_id SET NOT NULL;
DROP INDEX IF EXISTS idx_group_members_user_id;
CREATE UNIQUE INDEX idx_group_members_user_course
    ON group_members (user_id, course_id);
CREATE INDEX idx_group_members_course ON group_members (course_id);
