# INFOMAN1 Week 18 — Final Test Matrix

| Test Area | Expected Result | Status |
| --- | --- | --- |
| Schema Reconstruction | Clean MySQL build matches `webdev2` entities | PASS |
| Application CRUD & Persistence | Create/Read/Update/Delete persists in MySQL | PASS |
| Joined View / Report | Accurate joined output updates with base rows | PASS |
| Atomic Workflow & Rollback | Post-write failure leaves zero partial rows | PASS |
| SQL Savepoint | Partial rollback reverts only post-savepoint changes | PASS |
| Restricted Account Enforcement | Runtime allowed; DDL & report writes denied | PASS |
| Restore Verification | Backup restores cleanly to separate target DB | PASS |
