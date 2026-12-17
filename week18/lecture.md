# INFOMAN1 Week 18 — Database Design, Integrity & Defense Rationale

## 1. Relational Design & Normalization
The `task_tracker_w13` schema models `users`, `user_profiles`, `projects`, `task_items`, `tags`, and `task_transfers` with normalized PK/FK relationships to prevent update, insertion, and deletion anomalies.

## 2. View / Report Interpretation
Joined views aggregate and display task/project/user relationships directly from the base tables so changes to underlying rows immediately reflect in report queries.

## 3. Transactions, Rollback & Savepoints
- Multi-record workflows (e.g., task transfers) execute atomically within a transaction boundary so a post-write failure leaves no partial rows in MySQL.
- SQL savepoints demonstrate partial rollback (undoing only work after the savepoint) versus full rollback (undoing the entire transaction).

## 4. Access Control & Least Privilege
- Application runtime uses a restricted MySQL account (not `root`).
- Reporting uses a read-only account denied `INSERT`/`UPDATE`/`DELETE` operations.
- Schema DDL (`DROP`/`ALTER`) is denied for restricted accounts.

## 5. Root-Cause Diagnosis (Fixed Defect)
Legacy lab entity files in `webdev2` caused Hibernate `Schema-validation: missing table [pet]` failures during CI integration tests against `task_tracker_w13`. Removing the non-capstone entities aligned the application model with the final MySQL schema and restored green CI verification (commit `b96a697`).
