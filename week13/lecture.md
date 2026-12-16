# INFOMAN1 Week 13 (F1) â€” Connected Database Foundation and Views

## 1. Testable System Requirements
1. **REQ-01:** `app_users` stores unique `username` (>= 3 chars) and unique `email`.
2. **REQ-02:** `projects` requires a valid `owner_id` FK (`app_users`) and unique `project_name`.
3. **REQ-03:** `tasks` requires a valid `project_id` FK (`projects`) and `status` in `('TODO', 'IN_PROGRESS', 'DONE')`.
4. **REQ-04:** `task_tags` links `tasks` and `tags` with composite PK `(task_id, tag_id)`.
5. **REQ-05:** `vw_project_task_summary` provides a live join report without duplicating storage.
6. **REQ-06:** Browser reads MySQL rows exclusively through the Spring Boot REST API with zero DB secrets in JS.

## 2. Baseline Audit & Schema Ownership
- Existing JPA entities (`User`, `UserProfile`, `Project`, `TaskItem`, `Tag`) align with `schema.sql`, `seed.sql`, and `views.sql`.
- Spring Boot `ddl-auto` is set to `validate` so Hibernate never overwrites manual constraints or views.

## 3. ERD, Functional Dependencies & Anomaly Prevention
`user_profiles (1) <---0..1--- app_users (1) ---0..*---> projects (1) ---0..*---> tasks (0..* : 0..* via task_tags) ---> tags`
- Separating `app_users` from `projects` removes transitive dependencies (`project.id -> owner_id -> owner_email`), preventing update, insertion, and deletion anomalies in 3NF.

## 4. SQL Views vs. Base Tables
- `vw_project_task_summary` computes live `COUNT`/`SUM` aggregates across `projects`, `app_users`, and `tasks`. Updating `tasks.status` immediately updates view output without recreating the view. Because it uses `GROUP BY`, writes target base tables directly.

## 5. End-to-End Read Trace & Credential Security
- Browser `fetch()` -> `ProjectController` -> `@Transactional` `ProjectService` (`ProjectDTO`) -> Spring Data JPA / JDBC (port `3307`) -> MySQL (`task_tracker_w13`). Credentials remain in server environment variables (`DB_USERNAME`, `DB_PASSWORD`).