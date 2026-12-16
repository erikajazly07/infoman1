# Week 16 Checkpoint: SQL Integrity Verification Harness & CI Replay (F4)

- **Deliverables in `week16/`:**
  - `verify_integrity.sql`: Automated SQL verification script checking table/view catalog entries, `CHECK`/`FOREIGN KEY`/`UNIQUE` constraints, role counts, `vw_project_task_summary` output, and orphan/self-transfer invariants.
  - `evidence/integrity_verification.txt`: Captured MySQL 8.0 tabular output confirming 0 anomalies and full constraint integrity.
- **Cross-Repo CI Integration:** `webdev2/.github/workflows/ci.yml` checks out `infoman1` and replays `week13` through `week15` SQL scripts cleanly on every CI build.