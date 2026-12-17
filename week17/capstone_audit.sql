USE task_tracker_w13;
SELECT TABLE_NAME, TABLE_TYPE FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'task_tracker_w13' ORDER BY TABLE_TYPE, TABLE_NAME;
SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA = 'task_tracker_w13' AND CONSTRAINT_TYPE IN ('PRIMARY KEY','FOREIGN KEY','UNIQUE','CHECK') ORDER BY TABLE_NAME, CONSTRAINT_TYPE;
SELECT User, Host FROM mysql.user WHERE User IN ('tasktracker_app','tasktracker_report') ORDER BY User;
SELECT * FROM vw_project_task_summary ORDER BY project_id;
SELECT (SELECT COUNT(*) FROM tasks t LEFT JOIN projects p ON t.project_id=p.id WHERE p.id IS NULL) AS orphan_tasks, (SELECT COUNT(*) FROM task_transfers WHERE from_project_id=to_project_id) AS invalid_self_transfers;
