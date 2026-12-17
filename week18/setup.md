# INFOMAN1 Week 18 — Final Setup, Smoke Test & Restore Guide

1. **Create Database:** Create a clean disposable MySQL database (`task_tracker_w13`).
2. **Apply Schema & Seed:** Run the final schema, seed, and view scripts from `week18/release/` (or `week13/`–`week16/` SQL scripts).
3. **Configure Accounts:** Apply the sanitized least-privilege templates for the restricted runtime and read-only report accounts (supply passwords locally; never commit secrets).
4. **Run Application:** Switch to `webdev2` branch `finals`, configure DB environment variables, and start the Spring Boot app (`.\mvnw.cmd spring-boot:run`).
5. **Smoke Test:** Log in via the browser UI, perform CRUD on both resources, verify persistence in MySQL, and test the joined report view.
6. **Safe Restore:** Restore a sanitized backup into a separate target database and verify row counts and application connectivity.
