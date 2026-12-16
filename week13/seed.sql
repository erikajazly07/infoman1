USE task_tracker_w13;

INSERT INTO user_profiles (id, bio, avatar_url) VALUES
  (1, 'Backend & Database Lead for Capstone Systems', 'https://example.edu/avatars/erika.png'),
  (2, 'Frontend UI/UX & API Integration Specialist', 'https://example.edu/avatars/marco.png'),
  (3, 'QA & Cloud Deployment Coordinator', 'https://example.edu/avatars/claire.png');

INSERT INTO app_users (id, username, email, created_at, profile_id) VALUES
  (1, 'erika_dev', 'erika.jazly@lorma-demo.edu', '2026-11-01 08:30:00', 1),
  (2, 'marco_ui', 'marco.reyes@lorma-demo.edu', '2026-11-02 09:15:00', 2),
  (3, 'claire_qa', 'claire.santos@lorma-demo.edu', '2026-11-03 10:00:00', 3),
  (4, 'dan_observer', 'dan.cruz@lorma-demo.edu', '2026-11-04 11:45:00', NULL);

INSERT INTO projects (id, project_name, owner_id) VALUES
  (1, 'Capstone Task Tracker', 1),
  (2, 'Campus Event Scheduler', 1),
  (3, 'Library Equipment Lending', 2),
  (4, 'Unassigned Backlog Sandbox', 3);

INSERT INTO tasks (id, title, status, project_id) VALUES
  (1, 'Design 3NF MySQL schema and constraints', 'DONE', 1),
  (2, 'Implement Spring Boot paginated REST endpoints', 'DONE', 1),
  (3, 'Connect Vanilla JS read interface via fetch()', 'IN_PROGRESS', 1),
  (4, 'Configure venue capacity conflict checks', 'IN_PROGRESS', 2),
  (5, 'Build student QR check-in scanner endpoint', 'TODO', 2),
  (6, 'Normalize borrower loan ledger tables', 'TODO', 3);

INSERT INTO tags (id, label) VALUES
  (1, 'backend'),
  (2, 'database'),
  (3, 'frontend'),
  (4, 'urgent');

INSERT INTO task_tags (task_id, tag_id) VALUES
  (1, 2),
  (2, 1),
  (3, 3),
  (3, 4),
  (4, 1),
  (6, 2);