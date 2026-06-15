UPDATE topics t
SET proposing_group_id = g.id
FROM groups g
JOIN group_members gm ON gm.group_id = g.id
WHERE t.proposing_group_id IS NULL
  AND t.is_custom = TRUE
  AND t.proposed_by = gm.user_id
  AND t.course_id = g.course_id;
