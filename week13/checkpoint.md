# INFOMAN1 Week 13 (F1) â€” Checkpoint Documentation

- **MySQL Version:** `8.0+` (InnoDB, Port `3307`, Database `task_tracker_w13`)
- **Configuration Variables:** `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD`
- **Linked WEBDEV2 Application:** `https://github.com/erikajazly07/webdev2/tree/week13` (Root `/`)

## Execution Order
1. `week13/schema.sql`
2. `week13/seed.sql`
3. `week13/views.sql`
4. `week13/evidence/verify_week13.sql`

## Requirement-to-Evidence Table
| Req ID | Requirement | Artifact | Evidence | Status |
| :--- | :--- | :--- | :--- | :--- |
| `REQ-01` | Unique `username` & `email` | `schema.sql` | `evidence/mysql_verification_output.txt` | Verified |
| `REQ-02` | Valid `owner_id` FK & unique `project_name` | `schema.sql` | `evidence/mysql_verification_output.txt` (Errors 1062, 1452) | Verified |
| `REQ-03` | Valid `project_id` FK & `status` CHECK | `schema.sql` | `evidence/mysql_verification_output.txt` (Error 3819) | Verified |
| `REQ-04` | M:N task tagging (`task_tags`) | `schema.sql`, `seed.sql` | `evidence/mysql_verification_output.txt` | Verified |
| `REQ-05` | Live join view (`vw_project_task_summary`) | `views.sql` | `evidence/mysql_verification_output.txt` | Verified |
| `REQ-06` | Browser reads MySQL via REST API | `webdev2` (`week13`) | `webdev2/docs/week13/evidence/` | Verified |