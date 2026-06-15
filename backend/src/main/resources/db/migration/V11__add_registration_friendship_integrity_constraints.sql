CREATE UNIQUE INDEX IF NOT EXISTS idx_registrations_one_active_per_group
    ON registrations (group_id)
    WHERE status IN ('pending', 'approved');

CREATE UNIQUE INDEX IF NOT EXISTS idx_friendships_unordered_pair
    ON friendships (
        LEAST(sender_id, receiver_id),
        GREATEST(sender_id, receiver_id)
    );
