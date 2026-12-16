USE task_tracker_w13;

CREATE OR REPLACE VIEW vw_project_task_summary AS
SELECT
    p.id AS project_id,
    p.project_name,
    u.id AS owner_id,
    u.username AS owner_username,
    u.email AS owner_email,
    COUNT(t.id) AS total_tasks,
    SUM(CASE WHEN t.status = 'DONE' THEN 1 ELSE 0 END) AS completed_tasks,
    SUM(CASE WHEN t.status = 'IN_PROGRESS' THEN 1 ELSE 0 END) AS in_progress_tasks,
    SUM(CASE WHEN t.status = 'TODO' THEN 1 ELSE 0 END) AS todo_tasks
FROM projects p
INNER JOIN app_users u ON u.id = p.owner_id
LEFT JOIN tasks t ON t.project_id = p.id
GROUP BY p.id, p.project_name, u.id, u.username, u.email;

CREATE OR REPLACE VIEW vw_task_details AS
SELECT
    t.id AS task_id,
    t.title AS task_title,
    t.status AS task_status,
    p.id AS project_id,
    p.project_name,
    u.username AS owner_username
FROM tasks t
INNER JOIN projects p ON p.id = t.project_id
INNER JOIN app_users u ON u.id = p.owner_id;