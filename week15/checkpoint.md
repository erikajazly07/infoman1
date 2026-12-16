# Week 15 Checkpoint: Least-Privilege MySQL Accounts & Evidence (F3)

- **Deliverables in `week15/`:**
  - `migration_w15.sql`: Additive schema migration adding `password_hash` and `role` (`MANAGER` / `READER`) to `app_users`.
  - `access_control.sql`: Provisioning script defining `tasktracker_app` (table-level DML only) and `tasktracker_report` (view-only `SELECT` on `vw_project_task_summary`) with safe credential placeholders.
  - `evidence/grants_setup.txt`: `SHOW GRANTS` verification for both restricted accounts.
  - `evidence/app_session_allowed.txt` & `evidence/app_session_denied_ddl.txt`: Proof that `tasktracker_app` can query/mutate application tables while being blocked (`ERROR 1142`) from DDL (`CREATE TABLE`).
  - `evidence/report_session_allowed.txt` & `evidence/report_session_denied_write.txt`: Proof that `tasktracker_report` can query `vw_project_task_summary` while being blocked (`ERROR 1142`) from `UPDATE tasks`.
  - `evidence/report_revoke_and_restore.txt`: Proof of live `REVOKE SELECT` denial (`ERROR 1044`) followed by `GRANT SELECT` restoration.