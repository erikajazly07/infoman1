-- ============================================================================
-- INFOMAN1 Week 15 (F3): Sanitized Least-Privilege Access Control Template
-- Target Schema: task_tracker_w13 (MySQL 8.0+, Port 3307)
--
-- SECURITY NOTICE:
--   Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD> locally before
--   running as an administrative connection. NEVER commit real passwords to Git.
-- ============================================================================

USE task_tracker_w13;

-- 1. Create approved reporting view (INVOKER vs DEFINER security documented in lecture.md)
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_project_task_summary AS
SELECT
    p.id AS project_id,
    p.project_name,
    u.username AS owner_username,
    COUNT(t.id) AS total_tasks,
    SUM(CASE WHEN t.status = 'DONE' THEN 1 ELSE 0 END) AS done_tasks,
    SUM(CASE WHEN t.status = 'IN_PROGRESS' THEN 1 ELSE 0 END) AS in_progress_tasks,
    SUM(CASE WHEN t.status = 'TODO' THEN 1 ELSE 0 END) AS todo_tasks
FROM projects p
JOIN app_users u ON u.id = p.owner_id
LEFT JOIN tasks t ON t.project_id = p.id
GROUP BY p.id, p.project_name, u.username;

-- 2. Provision restricted runtime application account (no CREATE/ALTER/DROP/GRANT)
CREATE USER IF NOT EXISTS 'tasktracker_app'@'localhost'
    IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON task_tracker_w13.*
    TO 'tasktracker_app'@'localhost';

-- 3. Provision read-only reporting account (scoped strictly to approved summary view)
CREATE USER IF NOT EXISTS 'tasktracker_report'@'localhost'
    IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT
    ON task_tracker_w13.vw_project_task_summary
    TO 'tasktracker_report'@'localhost';

-- 4. Inspect effective grants
SHOW GRANTS FOR 'tasktracker_app'@'localhost';
SHOW GRANTS FOR 'tasktracker_report'@'localhost';

-- ============================================================================
-- 5. Revoke & Restore Demonstration Commands (run as administrator during audit)
-- ============================================================================
-- REVOKE SELECT ON task_tracker_w13.vw_project_task_summary FROM 'tasktracker_report'@'localhost';
-- GRANT SELECT ON task_tracker_w13.vw_project_task_summary TO 'tasktracker_report'@'localhost';