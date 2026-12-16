# INFOMAN1 Week 14 (F2) — Transactions, Atomicity, and Concurrency Control

## 1. ACID Properties in the Task Tracker Domain
All tables in `task_tracker_w13` (`app_users`, `user_profiles`, `projects`, `tasks`, `tags`, `task_tags`, and `task_transfers`) use the **InnoDB** storage engine (`ENGINE=InnoDB`), ensuring full ACID compliance for multi-record business operations:

- **Atomicity:** When a task is transferred from one project to another via `POST /api/tasks/{id}/transfer`, both the `tasks` update (`project_id` and `status`) and the `task_transfers` audit log insertion succeed together on `COMMIT` or revert together on `ROLLBACK`. No task can move projects without an audit trail.
- **Consistency:** Database constraints (`fk_tasks_project`, `fk_tt_from_project`, `fk_tt_to_project`, `chk_tasks_valid_status`, `chk_tt_diff_projects`) and application business rules (forbidding transfers of `DONE` tasks or transfers to the same project) preserve valid relational state before and after every transaction.
- **Isolation:** InnoDB defaults to `REPEATABLE READ`, preventing dirty reads and non-repeatable reads across concurrent sessions. For high-contention task transfers, explicit row-level locking (`SELECT ... FOR UPDATE` / `LockModeType.PESSIMISTIC_WRITE`) serializes access to the affected parent `projects` rows.
- **Durability:** Once `COMMIT` returns, InnoDB flushes redo log records to disk so committed task assignments and audit entries survive application restarts or power interruptions.

## 2. Explicit Transactions, Rollbacks, and Savepoints
In `infoman1/week14/transactions.sql`, three explicit transaction patterns are demonstrated:
1. **`START TRANSACTION ... COMMIT`:** Reassigns a task (`UPDATE tasks`) and records its audit history (`INSERT INTO task_transfers`) as one atomic unit.
2. **`START TRANSACTION ... ROLLBACK`:** Executes the first mutation (`UPDATE tasks`) inside an uncommitted transaction, then simulates an error before the second write and executes `ROLLBACK`, proving that uncommitted row modifications are completely discarded.
3. **`SAVEPOINT` & `ROLLBACK TO SAVEPOINT`:** Establishes an intermediate recovery marker (`SAVEPOINT after_title_update`) after Mutation A, performs Mutation B, rolls back only Mutation B via `ROLLBACK TO SAVEPOINT`, and finally executes a full `ROLLBACK` to verify nested recovery control.

## 3. Application-Database Transaction Boundary & Deadlock Prevention
In the Spring Boot backend (`TaskItemRestService.transferTask`), `@Transactional` wraps the entire service method in a single JDBC transaction bound to the current thread:
- **Deterministic Lock Ordering:** Before mutating rows, the service locks both the source and destination `Project` rows in ascending primary-key order (`Math.min(sourceId, targetId)` then `Math.max(sourceId, targetId)`) using `ProjectRepository.findByIdForUpdate`. Locking resources in a consistent global order prevents circular-wait deadlocks when two users transfer tasks between the same pair of projects in opposite directions simultaneously.
- **Automatic Rollback on Unchecked Exceptions:** Any `RuntimeException` thrown after `saveAndFlush` (such as a constraint conflict or the controlled `simulateFailure` hook) triggers Spring's transaction interceptor to issue `ROLLBACK` on the underlying MySQL connection.