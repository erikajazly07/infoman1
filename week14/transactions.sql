-- ============================================================================
-- INFOMAN1 Week 14 (F2): Commit, Rollback, and Savepoint Demonstrations
-- Target Schema: task_tracker_w13 (InnoDB, MySQL 8.0, Port 3307)
-- Prerequisites:
--   1. Execute infoman1/week13/schema.sql and infoman1/week13/seed.sql
--   2. Execute infoman1/week14/migration_w14.sql (creates task_transfers table)
-- ============================================================================

USE task_tracker_w13;

-- Clean any leftover disposable test rows from prior runs (id >= 100)
DELETE FROM task_transfers WHERE task_id >= 100;
DELETE FROM tasks WHERE id >= 100;

-- Seed disposable test task #100 in Project #1 ('Capstone Task Tracker', status 'TODO')
INSERT INTO tasks (id, title, status, project_id)
VALUES (100, 'Disposable Transaction Test Task', 'TODO', 1);

-- ============================================================================
-- SCENARIO 1: SUCCESSFUL MULTI-RECORD ATOMIC WORKFLOW (COMMIT)
-- Business Invariant:
--   A task is reassigned from Project #1 to Project #2 (status -> IN_PROGRESS)
--   AND a matching audit row is recorded in task_transfers within one transaction.
-- ============================================================================
SELECT '=== SCENARIO 1: BEFORE COMMIT ===' AS section;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;
SELECT id, task_id, from_project_id, to_project_id, note FROM task_transfers WHERE task_id = 100;

START TRANSACTION;
SELECT id, project_name FROM projects WHERE id IN (1, 2) ORDER BY id FOR UPDATE;

UPDATE tasks
SET project_id = 2, status = 'IN_PROGRESS'
WHERE id = 100 AND project_id = 1 AND status <> 'DONE';

SELECT ROW_COUNT() AS updated_task_rows;

INSERT INTO task_transfers (task_id, from_project_id, to_project_id, note)
VALUES (100, 1, 2, 'Scenario 1: Committed atomic transfer');

COMMIT;

SELECT '=== SCENARIO 1: AFTER COMMIT ===' AS section;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;
SELECT id, task_id, from_project_id, to_project_id, note FROM task_transfers WHERE task_id = 100;

-- ============================================================================
-- SCENARIO 2: CONTROLLED POST-WRITE FAILURE & FULL ROLLBACK
-- ============================================================================
SELECT '=== SCENARIO 2: BEFORE FAILED TRANSFER ===' AS section;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;
SELECT COUNT(*) AS transfer_count_before FROM task_transfers WHERE task_id = 100;

START TRANSACTION;
SELECT id, project_name FROM projects WHERE id IN (2, 3) ORDER BY id FOR UPDATE;

UPDATE tasks
SET project_id = 3, status = 'TODO'
WHERE id = 100 AND project_id = 2;

SELECT ROW_COUNT() AS uncommitted_task_rows_changed;
SELECT id, status, project_id AS uncommitted_project_id FROM tasks WHERE id = 100;

ROLLBACK;

SELECT '=== SCENARIO 2: AFTER FULL ROLLBACK ===' AS section;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;
SELECT COUNT(*) AS transfer_count_after FROM task_transfers WHERE task_id = 100;

-- ============================================================================
-- SCENARIO 3: SAVEPOINT PARTIAL ROLLBACK VS. FINAL FULL ROLLBACK
-- ============================================================================
SELECT '=== SCENARIO 3: SAVEPOINT DEMONSTRATION ===' AS section;
START TRANSACTION;

UPDATE tasks SET title = 'Updated Title Before Savepoint' WHERE id = 100;
SAVEPOINT after_title_update;

UPDATE tasks SET status = 'DONE' WHERE id = 100;
SELECT 'Inside tx after Mutation B (both title and status changed):' AS step;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;

ROLLBACK TO SAVEPOINT after_title_update;
SELECT 'Inside tx after ROLLBACK TO SAVEPOINT (title kept, status reverted to IN_PROGRESS):' AS step;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;

ROLLBACK;
SELECT 'After final full ROLLBACK (both mutations discarded):' AS step;
SELECT id, title, status, project_id FROM tasks WHERE id = 100;

DELETE FROM task_transfers WHERE task_id = 100;
DELETE FROM tasks WHERE id = 100;