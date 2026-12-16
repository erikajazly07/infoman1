# Week 16 Lecture Reflection: Automated Schema & Integrity Verification Harness (F4)

## 1. Reproducible Database Verification
As a relational schema evolves across migrations (`week13` baseline -> `week14` audit table -> `week15` RBAC columns), automated SQL assertions verify that constraints, views, and data invariants remain intact before and after application test runs.

## 2. Verification Coverage (`verify_integrity.sql`)
- **Catalog & View Presence:** Confirms all base tables (`app_users`, `projects`, `tasks`, `task_transfers`, `user_profiles`, `tags`, `task_tags`) and reporting views (`vw_project_task_summary`, `vw_task_details`) exist in `task_tracker_w13`.
- **Constraint Enforcement:** Confirms all `CHECK`, `FOREIGN KEY`, and `UNIQUE` constraints remain active (`chk_tasks_valid_status`, `chk_tt_diff_projects`, `fk_tt_from_project`, `fk_tt_to_project`).
- **Zero-Anomaly Invariants:** Confirms `0` orphan tasks and `0` self-referential task transfers (`from_project_id = to_project_id`), and validates aggregate counts in `vw_project_task_summary`.