# Week 15 Lecture Reflection: Database Access Control & Least Privilege (F3)

## 1. Principle of Least Privilege in MySQL 8.0
During early development, applications commonly connect to MySQL as `root`, which grants unrestricted DDL (`DROP`, `ALTER`, `CREATE`), user administration, and cross-database access. In Milestone F3, we separated database responsibilities into three distinct identities:
1. **Schema Maintainer (`root` / DBA):** Used exclusively during controlled migrations (`migration_w15.sql`, `access_control.sql`) to evolve schema objects and manage privileges.
2. **Runtime Application User (`tasktracker_app`@`localhost`):** Granted only `SELECT, INSERT, UPDATE, DELETE` on the five application tables (`app_users`, `user_profiles`, `projects`, `tasks`, `task_transfers`) inside `task_tracker_w13`. DDL statements such as `CREATE TABLE` or `DROP TABLE` fail immediately with MySQL `ERROR 1142`.
3. **Read-Only Reporting User (`tasktracker_report`@`localhost`):** Granted `SELECT` exclusively on the reporting view `vw_project_task_summary` (`SHOW VIEW` + `SELECT`). Direct writes to base tables fail with `ERROR 1142`, and revoking the view privilege (`REVOKE SELECT`) immediately blocks view reads (`ERROR 1044`) until restored.

## 2. Schema Evolution & Credential Hygiene
`migration_w15.sql` added `password_hash` and `role` to `app_users` using additive `ALTER TABLE` statements without dropping existing rows. All committed SQL scripts (`access_control.sql`) use `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` placeholders so real credentials remain strictly local.