ALTER TABLE topics
    ADD COLUMN IF NOT EXISTS proposing_group_id UUID REFERENCES groups(id);

CREATE INDEX IF NOT EXISTS idx_topics_proposing_group
    ON topics (proposing_group_id);
