-- Assign SKILL_ADMIN role to wangmengli@xiaomi.com
INSERT INTO user_role_binding (user_id, role_id)
SELECT ua.id, r.id
FROM user_account ua
         CROSS JOIN role r
WHERE ua.email = 'wangmengli@xiaomi.com'
  AND r.code = 'SKILL_ADMIN'
  AND NOT EXISTS (
    SELECT 1 FROM user_role_binding urb
    WHERE urb.user_id = ua.id AND urb.role_id = r.id
);
