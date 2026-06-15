ALTER TABLE courses
    ADD COLUMN milestones JSONB NOT NULL DEFAULT '[]'::jsonb;
