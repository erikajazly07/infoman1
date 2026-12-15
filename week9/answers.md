# INFOMAN1 — Week 9 Lab Answers

Name: Erika Jazly Godoy
Student ID: 25101840
GitHub repo: https://github.com/erikajazly07/infoman1
Date submitted: December 15, 2026

## Task 1 — INNER JOIN Basics

**Approach / explanation:**
I joined `students` (aliased as `s`) and `orders` (aliased as `o`) using an explicit `INNER JOIN` on their shared key `s.student_id = o.student_id`, and sorted the output ascending by `o.order_id`. Because `INNER JOIN` only keeps rows with matching keys in both tables, only buyers with recorded orders—Ana Cruz (orders 101 and 102) and Dan Reyes (order 103)—appear in the 3-row result set.

**Code / query used (if applicable):**
```sql
SELECT s.student_name,
       s.program,
       o.order_id,
       o.order_date
FROM students s
INNER JOIN orders o ON s.student_id = o.student_id
ORDER BY o.order_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 1 Output](task1_output.png)

See `task1_output.png` and `lab9_queries.sql`. Console output:
```text
+--------------+---------+----------+------------+
| student_name | program | order_id | order_date |
+--------------+---------+----------+------------+
| Ana Cruz     | BSIT    |      101 | 2026-08-10 |
| Ana Cruz     | BSIT    |      102 | 2026-08-15 |
| Dan Reyes    | BSIT    |      103 | 2026-08-16 |
+--------------+---------+----------+------------+
3 rows in set (0.00 sec)
```

**Reflection question:**
Why does an INNER JOIN hide students who never ordered, and when is that exactly the behavior a sales report wants?
An `INNER JOIN` requires a matching `student_id` on both sides of the `ON` condition, so students with zero rows in `orders` have nothing to pair with and are excluded. In a sales or revenue report, that behavior is ideal because management only wants to calculate actual completed orders and real transactions without inflating rows with non-buyers.

## Task 2 — Finding Missing Relationships

**Approach / explanation:**
In Query (a), I used a `LEFT JOIN` from `students` to `orders` on `s.student_id = o.student_id` so every enrolled student is preserved on the left side even when no order exists. In Query (b), I added `WHERE o.order_id IS NULL` to isolate only the unmatched rows—returning **Ben Lim** (`student_id = 2`, BSCS) and **Cara Yu** (`student_id = 3`, BSIS) because neither student has any corresponding order record in the `orders` table.

**Code / query used (if applicable):**
```sql
-- (a) All students with matched orders (NULL where no order exists)
SELECT s.student_id,
       s.student_name,
       s.program,
       o.order_id,
       o.order_date
FROM students s
LEFT JOIN orders o ON s.student_id = o.student_id
ORDER BY s.student_id, o.order_id;

-- (b) Only students who never ordered
SELECT s.student_id,
       s.student_name,
       s.program,
       o.order_id
FROM students s
LEFT JOIN orders o ON s.student_id = o.student_id
WHERE o.order_id IS NULL
ORDER BY s.student_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 2 Output](task2_output.png)

See `task2_output.png` and `lab9_queries.sql`. Console outputs:
- **Query (a) — 5 rows:**
```text
+------------+--------------+---------+----------+------------+
| student_id | student_name | program | order_id | order_date |
+------------+--------------+---------+----------+------------+
|          1 | Ana Cruz     | BSIT    |      101 | 2026-08-10 |
|          1 | Ana Cruz     | BSIT    |      102 | 2026-08-15 |
|          2 | Ben Lim      | BSCS    | NULL     | NULL       |
|          3 | Cara Yu      | BSIS    | NULL     | NULL       |
|          4 | Dan Reyes    | BSIT    |      103 | 2026-08-16 |
+------------+--------------+---------+----------+------------+
5 rows in set (0.00 sec)
```
- **Query (b) — 2 rows (Ben Lim and Cara Yu appear because they have zero matching rows in `orders`, causing `o.order_id` to be `NULL`):**
```text
+------------+--------------+---------+----------+
| student_id | student_name | program | order_id |
+------------+--------------+---------+----------+
|          2 | Ben Lim      | BSCS    | NULL     |
|          3 | Cara Yu      | BSIS    | NULL     |
+------------+--------------+---------+----------+
2 rows in set (0.00 sec)
```

**Reflection question:**
What does NULL mean in the unmatched columns of a LEFT JOIN, and why must you test it with IS NULL instead of equals?
In a `LEFT JOIN`, `NULL` in right-table columns indicates the absence of a matching record in the right table rather than a stored text or numeric value. Because `NULL` represents an unknown/missing value in SQL three-valued logic, `o.order_id = NULL` evaluates to `UNKNOWN` (never `TRUE`), so `IS NULL` must be used instead.

## Task 3 — Four-Table Canteen Report

**Approach / explanation:**
I chained three `INNER JOIN` clauses starting from `students` (`s`) to `orders` (`o`), `order_items` (`oi`), and `menu_items` (`m`), giving each join its own explicit `ON` condition linking primary and foreign keys. I qualified shared columns like `student_id`, `order_id`, and `menu_id` with table aliases to prevent ambiguity, computed `(oi.quantity * m.price) AS line_total`, and sorted by `o.order_id, m.item_name`.

**Code / query used (if applicable):**
```sql
SELECT s.student_name,
       s.program,
       o.order_id,
       m.item_name,
       oi.quantity,
       m.price,
       (oi.quantity * m.price) AS line_total
FROM students s
INNER JOIN orders o ON s.student_id = o.student_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN menu_items m ON oi.menu_id = m.menu_id
ORDER BY o.order_id, m.item_name;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 3 Output](task3_output.png)

See `task3_output.png` and `lab9_queries.sql`. Console output:
```text
+--------------+---------+----------+--------------+----------+-------+------------+
| student_name | program | order_id | item_name    | quantity | price | line_total |
+--------------+---------+----------+--------------+----------+-------+------------+
| Ana Cruz     | BSIT    |      101 | Iced Tea     |        1 | 30.00 |      30.00 |
| Ana Cruz     | BSIT    |      101 | Siomai Rice  |        2 | 65.00 |     130.00 |
| Ana Cruz     | BSIT    |      102 | Burger Steak |        1 | 89.00 |      89.00 |
| Dan Reyes    | BSIT    |      103 | Siomai Rice  |        1 | 65.00 |      65.00 |
+--------------+---------+----------+--------------+----------+-------+------------+
4 rows in set (0.00 sec)
```

**Reflection question:**
Why does each JOIN in a multi-table chain need its own ON condition, and what goes wrong when two joins share one?
Each `JOIN` introduces one new table into the query pipeline and must specify how that specific table connects to an already-joined table via its key pair. If a `JOIN` is missing its own `ON` clause or shares another join's condition, MySQL either throws a syntax error or produces a Cartesian product (cross-joining every row of the unlinked table against all prior rows), multiplying row counts and totals erroneously.

## Task 4 — Aliases, Filters, and the Silent Inner Join

**Approach / explanation:**
Both Version 1 (`INNER JOIN` with `WHERE o.order_date >= '2026-08-01'`) and Version 2 (`LEFT JOIN` with `WHERE o.order_date >= '2026-08-01'`) return **4 rows** (only Ana Cruz's 3 line items and Dan Reyes's 1 line item), whereas a true outer-join report should return **6 rows** (those 4 order line items plus 1 `NULL` row each for Ben Lim and Cara Yu). Version 2 silently drops Ben Lim and Cara Yu because the `WHERE` clause executes *after* the `LEFT JOIN`, and their `NULL` `o.order_date` values fail `NULL >= '2026-08-01'`. Moving `AND o.order_date >= '2026-08-01'` into the `LEFT JOIN orders` `ON` clause (or adding `OR o.order_id IS NULL`) fixes the query and restores all **6 rows**.

**Code / query used (if applicable):**
```sql
-- Version 1: INNER JOIN filtered report (4 rows)
SELECT s.student_name AS buyer,
       o.order_date,
       m.item_name AS item,
       (oi.quantity * m.price) AS line_total
FROM students s
INNER JOIN orders o ON s.student_id = o.student_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN menu_items m ON oi.menu_id = m.menu_id
WHERE o.order_date >= '2026-08-01'
ORDER BY o.order_date DESC, o.order_id DESC;

-- Version 2: LEFT JOIN broken into a silent INNER JOIN by WHERE (4 rows)
SELECT s.student_name AS buyer,
       o.order_date,
       m.item_name AS item,
       (oi.quantity * m.price) AS line_total
FROM students s
LEFT JOIN orders o ON s.student_id = o.student_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN menu_items m ON oi.menu_id = m.menu_id
WHERE o.order_date >= '2026-08-01'
ORDER BY o.order_date DESC, o.order_id DESC;

-- Fixed Version: Move date predicate into ON clause to preserve non-buyers (6 rows)
SELECT s.student_name AS buyer,
       o.order_date,
       m.item_name AS item,
       (oi.quantity * m.price) AS line_total
FROM students s
LEFT JOIN orders o
       ON s.student_id = o.student_id
      AND o.order_date >= '2026-08-01'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN menu_items m ON oi.menu_id = m.menu_id
ORDER BY o.order_date DESC, s.student_id ASC;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 4 Output](task4_output.png)

See `task4_output.png` and `lab9_queries.sql`. Console outputs:
- **Version 1 & Version 2 (both return 4 rows; Ben Lim and Cara Yu are silently dropped in Version 2):**
```text
+-----------+------------+--------------+------------+
| buyer     | order_date | item         | line_total |
+-----------+------------+--------------+------------+
| Dan Reyes | 2026-08-16 | Siomai Rice  |      65.00 |
| Ana Cruz  | 2026-08-15 | Burger Steak |      89.00 |
| Ana Cruz  | 2026-08-10 | Siomai Rice  |     130.00 |
| Ana Cruz  | 2026-08-10 | Iced Tea     |      30.00 |
+-----------+------------+--------------+------------+
4 rows in set (0.00 sec)
```
- **Fixed Version (`AND o.order_date >= '2026-08-01'` inside `ON` clause — returns 6 rows, keeping Ben Lim and Cara Yu):**
```text
+-----------+------------+--------------+------------+
| buyer     | order_date | item         | line_total |
+-----------+------------+--------------+------------+
| Dan Reyes | 2026-08-16 | Siomai Rice  |      65.00 |
| Ana Cruz  | 2026-08-15 | Burger Steak |      89.00 |
| Ana Cruz  | 2026-08-10 | Siomai Rice  |     130.00 |
| Ana Cruz  | 2026-08-10 | Iced Tea     |      30.00 |
| Ben Lim   | NULL       | NULL         | NULL       |
| Cara Yu   | NULL       | NULL         | NULL       |
+-----------+------------+--------------+------------+
6 rows in set (0.00 sec)
```

**Reflection question:**
Why does adding WHERE on the right-side table remove the NULL rows a LEFT JOIN just preserved, and where should that rule live instead?
In SQL execution order, `LEFT JOIN` first generates `NULL`-padded rows for unmatched left-table records, and `WHERE` filters the combined result afterward; any comparison like `o.order_date >= '2026-08-01'` evaluates to `UNKNOWN` when `o.order_date` is `NULL`, discarding those rows. That filter belongs inside the `LEFT JOIN`'s `ON` clause (`ON s.student_id = o.student_id AND o.order_date >= '2026-08-01'`) so right-table rows are filtered *before* the outer join pads unmatched left rows with `NULL`.

## Task 5 — Reflection

**Approach / explanation:**
To synthesize the multi-table join concepts from Tasks 1–4, I contrasted transaction-focused `INNER JOIN` reporting against participation-focused `LEFT JOIN` auditing using concrete row-count evidence from the canteen database. I also documented the exact `WHERE`-on-right-table bug observed in Task 4, its 4-row vs. 6-row symptom, and how relocating the predicate into the `ON` clause resolves it.

**Code / query used (if applicable):**
```sql
-- Pattern used to preserve non-buyers while filtering right-side order dates:
SELECT s.student_name AS buyer, o.order_date, m.item_name AS item, (oi.quantity * m.price) AS line_total
FROM students s
LEFT JOIN orders o ON s.student_id = o.student_id AND o.order_date >= '2026-08-01'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN menu_items m ON oi.menu_id = m.menu_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
**Reflection (171 words):**
For a campus canteen report, I choose INNER JOIN when leadership needs completed transaction revenue or itemized sales, because only students who actually placed orders should appear. For example, in Task 1 and Task 3, INNER JOIN cleanly isolated Ana Cruz and Dan Reyes alongside their three valid orders without cluttering the sales ledger with empty rows. Conversely, I choose LEFT JOIN when auditing participation or identifying inactive accounts—such as Task 2, which kept every enrolled student on the left side so Ben Lim and Cara Yu surfaced with NULL orders. In Task 4, I observed how placing WHERE o.order_date >= '2026-08-01' on the right-side orders table silently turned a LEFT JOIN back into an INNER JOIN. The symptom was that the row count dropped from 6 rows down to 4 rows, completely erasing Ben Lim and Cara Yu because their NULL order_date values failed the >= comparison. I fixed this by moving AND o.order_date >= '2026-08-01' directly into the LEFT JOIN's ON clause, preserving all students while filtering order dates.

**Reflection question:**
Which join would you choose for an "all students including non-buyers" roster versus a "completed sales only" report, and what single symptom would tell you that you picked the wrong one?
I would choose `LEFT JOIN` (with `students` on the left) for the "all students including non-buyers" roster and `INNER JOIN` for the "completed sales only" report. The single clearest symptom of picking the wrong join is the presence or absence of non-buyers: if Ben Lim and Cara Yu vanish from the full student roster (dropping the count of distinct students from 4 to 2), you accidentally used an `INNER JOIN` (or broke a `LEFT JOIN` with a `WHERE` filter), whereas if rows with `NULL` `order_id` and `NULL` `line_total` appear in the completed sales report, you accidentally used an outer join.

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week9/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
