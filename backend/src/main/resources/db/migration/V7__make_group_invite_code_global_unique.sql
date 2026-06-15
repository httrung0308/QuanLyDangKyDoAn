ALTER TABLE groups
    ADD CONSTRAINT uk_groups_invite_code UNIQUE (invite_code);
