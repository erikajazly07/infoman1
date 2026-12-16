USE task_tracker_w13;

-- 1. Verify required tables and reporting view exist
SELECT TABLE_NAME, TABLE_TYPE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'task_tracker_w13'
ORDER BY TABLE_TYPE, TABLE_NAME;

-- 2. Verify CHECK constraints and FOREIGN KEY rules
SELECT CONSTRAINT_NAME, TABLE_NAME, CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'task_tracker_w13'
  AND CONSTRAINT_TYPE IN ('CHECK', 'FOREIGN KEY', 'UNIQUE')
ORDER BY TABLE_NAME, CONSTRAINT_TYPE, CONSTRAINT_NAME;

-- 3. Verify RBAC user distribution in app_users
SELECT role, COUNT(*) AS user_count
FROM app_users
GROUP BY role
ORDER BY role;

-- 4. Verify reporting view vw_project_task_summary returns consistent aggregate counts
SELECT * FROM vw_project_task_summary ORDER BY project_id;

-- 5. Verify no orphan tasks or invalid transfer records exist
SELECT COUNT(*) AS orphan_tasks
FROM tasks t
LEFT JOIN projects p ON t.project_id = p.id
WHERE p.id IS NULL;

SELECT COUNT(*) AS self_transfers
FROM task_transfers
WHERE from_project_id = to_project_id;