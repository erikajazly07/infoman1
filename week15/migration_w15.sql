USE task_tracker_w13;

ALTER TABLE app_users
    ADD COLUMN password_hash VARCHAR(100) NOT NULL DEFAULT '$2a$10$cG/z6b4UX2v1901CwFFHmO11y8KtQdXVquBE79oa30E8qNoWmC2DS',
    ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'MANAGER';

UPDATE app_users
SET password_hash = '$2a$10$cG/z6b4UX2v1901CwFFHmO11y8KtQdXVquBE79oa30E8qNoWmC2DS', role = 'MANAGER'
WHERE username IN ('erika_dev', 'marco_ui', 'claire_qa');

INSERT INTO app_users (username, email, password_hash, role)
SELECT 'viewer_student', 'viewer@lorma.edu', '$2a$10$cG/z6b4UX2v1901CwFFHmO11y8KtQdXVquBE79oa30E8qNoWmC2DS', 'READER'
WHERE NOT EXISTS (SELECT 1 FROM app_users WHERE username = 'viewer_student');