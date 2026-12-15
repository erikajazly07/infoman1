# INFOMAN1 Prelim Lab Exam — Written Answers & Explanations
**Database:** `toolshare_prelim` (Neighborhood Tool Library)

---

## Task 1 & Task 2 Summary: ERD & Relational Schema Decisions
* **Conceptual Entities (`task1_conceptual_erd.drawio` / `.png`):** `MEMBER`, `TOOL`, `CERTIFICATION`, and `STORAGE_LOCATION`.
* **Relationships & Cardinality:**
  * `MEMBER` (0..*) — *borrows* — (0..*) `TOOL` with relationship attributes `borrow_date` and `return_date`.
  * `MEMBER` (0..*) — *completes* — (0..*) `CERTIFICATION` with relationship attribute `completion_date`.
  * `TOOL` (0..*) — *requires* — (0..*) `CERTIFICATION`.
  * `TOOL` (0..*, total participation) — *stored in* — (1..1) `STORAGE_LOCATION`.
* **Logical Resolution (`task2_logical_erd.drawio` / `.png` & `task2_relational_schema.md`):**
  * All three M:N relationships are resolved into junction tables (`borrowing`, `member_certification`, and `tool_requirement`).
  * `borrowing` uses a surrogate primary key (`borrow_id`) so a member can borrow the same tool on multiple separate occasions without violating primary key uniqueness.
  * `member_certification` and `tool_requirement` use composite primary keys `(member_id, cert_id)` and `(tool_id, cert_id)` because a member only completes a given certification once and a tool only requires a given certification once.

---

## Task 3: MySQL Data Type Justifications
1. **`phone VARCHAR(20)` in `member` (instead of `INT` or `BIGINT`):**
   * Phone numbers are identifiers, not quantities used in arithmetic calculations. Storing `'09171234567'` as an `INT` would strip the leading zero (`0`), and `VARCHAR(20)` safely accommodates leading zeros, country codes (`+63`), dashes, or spaces.
2. **`location_code VARCHAR(10)` in `storage_location` and `tool` (instead of `INT`):**
   * Storage location codes in the specification are alphanumeric labels (`'A3'`, `'B1'`, `'C2'`). `VARCHAR(10)` preserves both the shelf letter and slot number as a natural primary key while keeping index storage compact.
3. **`return_date DATE NULL` in `borrowing`:**
   * Using `DATE` stores calendar dates cleanly without unnecessary time components, and explicitly allowing `NULL` represents an active loan where the tool has not yet been returned (`return_date IS NULL`).

---

## Task 5: Debug a Cross-Week Mismatch (Weeks 3–5)

### Broken Query Provided
```sql
SELECT borrow_date, return_date
FROM borrowing
WHERE member_name 'Maria Santos';
```

### 1. Why the Query Fails (Schema Design & DDL Level — Weeks 3 & 4)
1. **Missing Column (`Unknown column 'member_name' in 'where clause'`):** During relational schema normalization (Week 3) and DDL creation (Week 4), `member_name` was placed exclusively in the **`member`** table, while the **`borrowing`** junction table stores only the foreign key **`member_id`** (`INT NOT NULL REFERENCES member(member_id)`). Storing `member_name` inside `borrowing` would violate normalization rules and introduce update anomalies. Because `borrowing` has no `member_name` column, filtering on `member_name` inside `borrowing` triggers MySQL Error `1054 (42S22): Unknown column 'member_name' in 'where clause'`.
2. **Missing Comparison Operator (Syntax Error):** Even if the column existed, the `WHERE` clause omits the `=` equality operator between `member_name` and `'Maria Santos'`, triggering MySQL Error `1064 (42000)` syntax error.

### 2. Corrected Single-Table Queries
Following the two-step single-table lookup approach:

```sql
-- Step 1: Look up Maria Santos's member_id in the member table
SELECT member_id, member_name
FROM member
WHERE member_name = 'Maria Santos';
-- Result: member_id = 1

-- Step 2: Query the borrowing table filtering on member_id = 1
SELECT borrow_date, return_date
FROM borrowing
WHERE member_id = 1;
```

**Expected Output from Step 2 (2 rows):**
```text
+-------------+-------------+
| borrow_date | return_date |
+-------------+-------------+
| 2025-09-01  | 2025-09-10  |
| 2025-09-12  | NULL        |
+-------------+-------------+
```

### 3. Week 5 Concepts Illustrated by This Mistake
* **Single-Table Query Scope:** A single-table `SELECT ... FROM borrowing` query can only reference columns physically defined in the `borrowing` table's schema (`borrow_id`, `member_id`, `tool_id`, `borrow_date`, `return_date`). To filter by an attribute belonging to a related parent entity (`member_name`), one must first resolve the foreign key value (`member_id`) from the `member` table (or use a multi-table `JOIN` in later weeks).
* **SQL Comparison Operators & String Literals:** A `WHERE` predicate requires an explicit comparison operator (`=`) paired with a single-quoted string literal (`'Maria Santos'`).
