# INFOMAN1 Week 14 (F2) — Checkpoint Report

- **Database Engine:** MySQL `8.0+` (`InnoDB`, Port `3307`, Schema `task_tracker_w13`)
- **Repository Folder:** `infoman1/week14` (`https://github.com/erikajazly07/infoman1/tree/main/week14`)
- **Connected Application Branch:** `webdev2` (`week14`)

## Deliverables Checklist
1. `infoman1/week14/migration_w14.sql` — Additive InnoDB DDL creating the `task_transfers` audit ledger with foreign keys (`fk_tt_task`, `fk_tt_from_project`, `fk_tt_to_project`) and check constraint (`chk_tt_diff_projects`).
2. `infoman1/week14/transactions.sql` — Repeatable SQL script demonstrating `START TRANSACTION` + `COMMIT`, post-write failure + `ROLLBACK`, and `SAVEPOINT` + `ROLLBACK TO SAVEPOINT`.
3. `infoman1/week14/evidence/sql_transactions_output.txt` — Captured tabular MySQL execution output verifying before/after state for all three scenarios.
4. `infoman1/week14/evidence/app_tx_verification.txt` — MySQL state verification proving the Spring Boot `@Transactional` endpoint (`POST /api/tasks/{id}/transfer`) commits both tables on success and rolls back both tables on failure.

## Transaction Evidence Summary
| Scenario | Transaction Control | Before-State (`tasks` / `task_transfers`) | After-State (`tasks` / `task_transfers`) | Result |
| :--- | :--- | :--- | :--- | :--- |
| **1. Atomic Task Transfer** | `START TRANSACTION` ... `COMMIT` | Task `#100` in Project `#1` (`TODO`), `0` audit rows | Task `#100` in Project `#2` (`IN_PROGRESS`), `1` audit row (`1 -> 2`) | **Committed atomically** |
| **2. Post-Write Failure** | `UPDATE tasks` ... `ROLLBACK` | Task `#100` in Project `#2` (`IN_PROGRESS`), `1` audit row | Task `#100` still in Project `#2` (`IN_PROGRESS`), still `1` audit row | **Full rollback verified** |
| **3. Savepoint Recovery** | `SAVEPOINT` -> `ROLLBACK TO SAVEPOINT` -> `ROLLBACK` | Task `#100` title `'Disposable Transaction Test Task'`, status `'IN_PROGRESS'` | Partial rollback kept title & reverted status; final `ROLLBACK` restored original title | **Savepoint & full rollback verified** |