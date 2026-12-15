# INFOMAN1 — Week 10 Lab Answers

Name: Erika Jazly Godoy
Student ID: 25101840
GitHub repo: https://github.com/erikajazly07/infoman1
Date submitted: December 15, 2026

## Task 1 — Safe INSERT

**Approach / explanation:**
I inserted the Scientific Calculator (`CALC-SCI-001`) and Compass (`CMP-001`) into `products` by explicitly listing `(product_name, sku, price, stock_quantity, status)` while omitting the auto-increment `product_id`, running a `SELECT` verification immediately after each insert. I also documented a rejected `INSERT` passing `'FREE'` into the `DECIMAL(10,2)` `price` column, which MySQL rejects with `ERROR 1366: Incorrect decimal value` (and after Task 4, duplicate SKUs or `price <= 0` are likewise rejected by constraints).

**Code / query used (if applicable):**
```sql
-- Insert 1: Scientific Calculator
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Scientific Calculator', 'CALC-SCI-001', 850.00, 20, 'Active');

SELECT product_id, product_name, sku, price, stock_quantity, status
FROM products
WHERE product_id = 6;

-- Insert 2: Compass
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Compass', 'CMP-001', 120.00, 50, 'Active');

SELECT product_id, product_name, sku, price, stock_quantity, status
FROM products
ORDER BY product_id;

-- Rejected INSERT example (data type mismatch on DECIMAL price column):
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Protractor', 'PRT-001', 'FREE', 15, 'Active');
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 1 Output](task1_output.png)

See `task1_output.png` and `lab10_queries.sql`. Console outputs:
- **After Insert 1 (`Scientific Calculator` assigned `product_id = 6`):**
```text
+------------+-----------------------+--------------+--------+----------------+--------+
| product_id | product_name          | sku          | price  | stock_quantity | status |
+------------+-----------------------+--------------+--------+----------------+--------+
|          6 | Scientific Calculator | CALC-SCI-001 | 850.00 |             20 | Active |
+------------+-----------------------+--------------+--------+----------------+--------+
1 row in set (0.00 sec)
```
- **After Insert 2 (`Compass` assigned `product_id = 7`, total 7 products):**
```text
+------------+-----------------------+--------------+--------+----------------+--------+
| product_id | product_name          | sku          | price  | stock_quantity | status |
+------------+-----------------------+--------------+--------+----------------+--------+
|          1 | Notebook              | NB-001       |  45.00 |            100 | Active |
|          2 | Ballpen               | BP-001       |  15.00 |            250 | Active |
|          3 | USB Drive             | USB-001      | 350.00 |             30 | Active |
|          4 | Ruler                 | RL-001       |  25.00 |             80 | Active |
|          5 | Eraser                | ER-001       |  10.00 |            200 | Active |
|          6 | Scientific Calculator | CALC-SCI-001 | 850.00 |             20 | Active |
|          7 | Compass               | CMP-001      | 120.00 |             50 | Active |
+------------+-----------------------+--------------+--------+----------------+--------+
7 rows in set (0.00 sec)
```
- **Rejected INSERT output:**
```text
ERROR 1366 (HY000): Incorrect decimal value: 'FREE' for column 'price' at row 1
```

**Reflection question:**
Why does listing target columns explicitly make an INSERT safer, and what fills in for columns you omit?
Listing target columns explicitly binds each value in `VALUES (...)` to a named column rather than relying on positional table order, so future `ALTER TABLE ADD COLUMN` changes will never shift values into the wrong fields or break existing scripts. Any column omitted from the explicit column list automatically receives its next `AUTO_INCREMENT` sequence number (if defined), its column `DEFAULT` value, or `NULL` (if nullable with no default).

## Task 2 — UPDATE & DELETE Without Collateral Damage

**Approach / explanation:**
For both data modifications, I followed the preview-then-execute discipline using the stable primary key `product_id` (`product_id = 6` for Scientific Calculator and `product_id = 5` for Eraser, which had no dependent rows in `sales`). First I ran `SELECT ... WHERE product_id = ?` to confirm only the exact target row matched, then executed the `UPDATE` and `DELETE` with that identical `WHERE` clause, and finally ran `SELECT` again to verify the updated price (`875.00`) and reduced 6-row table.

**Code / query used (if applicable):**
```sql
-- 2A. Update Scientific Calculator price (850.00 -> 875.00) using product_id = 6
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 6;
UPDATE products SET price = 875.00 WHERE product_id = 6;
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 6;

-- 2B. Remove Eraser test row using product_id = 5
SELECT product_id, product_name, sku, price, stock_quantity FROM products WHERE product_id = 5;
DELETE FROM products WHERE product_id = 5;
SELECT product_id, product_name, sku, price, stock_quantity, status FROM products ORDER BY product_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 2 Output](task2_output.png)

See `task2_output.png` and `lab10_queries.sql`. Console outputs:
- **2A Preview & Verify (`product_id = 6`):**
```text
-- Preview:
+------------+-----------------------+--------------+--------+
| product_id | product_name          | sku          | price  |
+------------+-----------------------+--------------+--------+
|          6 | Scientific Calculator | CALC-SCI-001 | 850.00 |
+------------+-----------------------+--------------+--------+

-- Verify after UPDATE:
+------------+-----------------------+--------------+--------+
| product_id | product_name          | sku          | price  |
+------------+-----------------------+--------------+--------+
|          6 | Scientific Calculator | CALC-SCI-001 | 875.00 |
+------------+-----------------------+--------------+--------+
```
- **2B Preview & Verify (`product_id = 5` deleted, 6 rows remain):**
```text
-- Preview:
+------------+--------------+--------+-------+----------------+
| product_id | product_name | sku    | price | stock_quantity |
+------------+--------------+--------+-------+----------------+
|          5 | Eraser       | ER-001 | 10.00 |            200 |
+------------+--------------+--------+-------+----------------+

-- Verify after DELETE:
+------------+-----------------------+--------------+--------+----------------+--------+
| product_id | product_name          | sku          | price  | stock_quantity | status |
+------------+-----------------------+--------------+--------+----------------+--------+
|          1 | Notebook              | NB-001       |  45.00 |            100 | Active |
|          2 | Ballpen               | BP-001       |  15.00 |            250 | Active |
|          3 | USB Drive             | USB-001      | 350.00 |             30 | Active |
|          4 | Ruler                 | RL-001       |  25.00 |             80 | Active |
|          6 | Scientific Calculator | CALC-SCI-001 | 875.00 |             20 | Active |
|          7 | Compass               | CMP-001      | 120.00 |             50 | Active |
+------------+-----------------------+--------------+--------+----------------+--------+
6 rows in set (0.00 sec)
```
- **Consequence without `WHERE` clauses:** Omitting `WHERE` on the `UPDATE` would have overwritten the `price` of **all 7 products** to `875.00`, while omitting `WHERE` on the `DELETE` would have attempted to wipe out **every row** in `products` (failing on products `1` and `2` due to foreign key references in `sales`, or deleting all unreferenced catalog items).

**Reflection question:**
What would your UPDATE and DELETE have done without their WHERE clauses, and why is a stable identifier safer than a name?
Without `WHERE`, `UPDATE` modifies every single row in the table and `DELETE` wipes out every row in the table. Targeting a stable primary key (`product_id`) is safer than matching `product_name` because primary keys are unique and immutable, whereas product names can have duplicates, typos, or partial matches that cause unintended rows to be altered or deleted.

## Task 3 — Self Join & Cross Join

**Approach / explanation:**
In Query (a), I joined `employees AS e` to `employees AS m` using `LEFT JOIN` on `e.manager_id = m.employee_id` so every staff member appears alongside their supervisor's name. `LEFT JOIN` preserves **Lea Ramos** (`employee_id = 1`) with a `NULL` manager because she is the top-level manager (`manager_id IS NULL`), whereas an `INNER JOIN` would have hidden her. In Query (b), I used `CROSS JOIN` between `colors` (3 rows) and `sizes` (3 rows) to generate all **9** color-size combinations, which is useful for generating product variant matrices (such as notebook or uniform SKUs) and must always use explicit `CROSS JOIN` syntax rather than an accidental omitted `ON` clause.

**Code / query used (if applicable):**
```sql
-- 3A. Self join of employees to display employee and manager names
SELECT e.employee_id,
       e.employee_name AS employee,
       m.employee_name AS manager
FROM employees AS e
LEFT JOIN employees AS m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- 3B. CROSS JOIN of colors and sizes (3 x 3 = 9 combinations)
SELECT c.color_name,
       s.size_name
FROM colors c
CROSS JOIN sizes s
ORDER BY c.color_name, s.size_name;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 3 Output](task3_output.png)

See `task3_output.png` and `lab10_queries.sql`. Console outputs:
- **3A Self Join Output (3 rows — Lea Ramos kept with `NULL` manager):**
```text
+-------------+-------------+-----------+
| employee_id | employee    | manager   |
+-------------+-------------+-----------+
|           1 | Lea Ramos   | NULL      |
|           2 | Carlo Reyes | Lea Ramos |
|           3 | Dana Cruz   | Lea Ramos |
+-------------+-------------+-----------+
3 rows in set (0.00 sec)
```
- **3B Cross Join Output (9 rows — all color-size pairs):**
```text
+------------+-----------+
| color_name | size_name |
+------------+-----------+
| Blue       | L         |
| Blue       | M         |
| Blue       | S         |
| Green      | L         |
| Green      | M         |
| Green      | S         |
| Red        | L         |
| Red        | M         |
| Red        | S         |
+------------+-----------+
9 rows in set (0.00 sec)
```

**Reflection question:**
Why does the self join need two aliases and a LEFT JOIN, and when is a CROSS JOIN the deliberate choice rather than a missing ON?
A self join queries the same table twice in one statement, so two distinct aliases (`e` for subordinate and `m` for manager) are mandatory to disambiguate which copy each column belongs to, and `LEFT JOIN` ensures top-level employees whose `manager_id` is `NULL` are not dropped. `CROSS JOIN` is the deliberate choice when you genuinely need the full Cartesian product of two small lookup sets—such as generating every `(color, size)` variant matrix for bookstore merchandise—written explicitly so reviewers know the multiplication is intentional.

## Task 4 — Constraints & Table Evolution

**Approach / explanation:**
I evolved `products` using `ALTER TABLE` to add `contact_number VARCHAR(20)`, then enforced `product_name NOT NULL` (via `MODIFY COLUMN`), `sku UNIQUE` (via `ADD CONSTRAINT ... UNIQUE`), and `CHECK (price > 0)` (via `ADD CONSTRAINT ... CHECK`). For each rule, I executed one valid `INSERT` that succeeded and one invalid `INSERT` that MySQL rejected with a specific constraint error (`1048`, `1062`, and `3819`). Note that in MySQL 8.0+, `ALTER TABLE ... MODIFY COLUMN` requires repeating the full column data type (`VARCHAR(100) NOT NULL`), and `CHECK` constraints are actively enforced starting in MySQL 8.0.16 (whereas older MySQL 5.7 parsed `CHECK` syntax without enforcing it).

**Code / query used (if applicable):**
```sql
-- 4A. Add contact_number column
ALTER TABLE products ADD COLUMN contact_number VARCHAR(20);

-- 4B-1. Enforce product_name NOT NULL
ALTER TABLE products MODIFY COLUMN product_name VARCHAR(100) NOT NULL;
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Highlighter', 'HL-001', 35.00, 60, 'Active'); -- Passes
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES (NULL, 'NULL-NAME-01', 35.00, 60, 'Active'); -- Rejected (Error 1048)

-- 4B-2. Enforce sku UNIQUE
ALTER TABLE products ADD CONSTRAINT uq_products_sku UNIQUE (sku);
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Correction Tape', 'CT-001', 40.00, 90, 'Active'); -- Passes
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Duplicate Notebook', 'NB-001', 50.00, 10, 'Active'); -- Rejected (Error 1062)

-- 4B-3. Enforce CHECK (price > 0)
ALTER TABLE products ADD CONSTRAINT chk_products_price_positive CHECK (price > 0);
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Folder', 'FLD-001', 25.00, 120, 'Active'); -- Passes
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Free Sample', 'FREE-001', 0.00, 10, 'Active'); -- Rejected (Error 3819)
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 4 Output](task4_output.png)

See `task4_output.png` and `lab10_queries.sql`. Summary of passing vs. rejected writes:
1. **`product_name NOT NULL`:**
   - *Valid write:* `'Highlighter'` (`HL-001`) -> `Query OK, 1 row affected`
   - *Rejected write:* `NULL` product name (`NULL-NAME-01`) -> `ERROR 1048 (23000): Column 'product_name' cannot be null`
2. **`sku UNIQUE`:**
   - *Valid write:* `'Correction Tape'` (`CT-001`) -> `Query OK, 1 row affected`
   - *Rejected write:* Duplicate SKU `'NB-001'` -> `ERROR 1062 (23000): Duplicate entry 'NB-001' for key 'products.uq_products_sku'`
3. **`CHECK (price > 0)`:**
   - *Valid write:* `'Folder'` (`FLD-001`, `25.00`) -> `Query OK, 1 row affected`
   - *Rejected write:* Non-positive price `0.00` (`FREE-001`) -> `ERROR 3819 (HY000): Check constraint 'chk_products_price_positive' is violated.`

**Reflection question:**
Why do constraints block future bad writes without repairing old bad rows, and what must you do before adding NOT NULL?
Constraints act as gatekeepers on subsequent `INSERT` and `UPDATE` operations rather than data-cleaning scripts; MySQL validates existing rows when `ALTER TABLE` runs and aborts the schema change if legacy data already violates the new rule. Therefore, before adding `NOT NULL` to a column, you must first audit for `NULL` rows (`SELECT * FROM products WHERE product_name IS NULL`) and backfill or delete them via `UPDATE`/`DELETE`.

## Task 5 — Reflection

**Approach / explanation:**
To connect the safe DML and integrity rules from Tasks 1–4, I contrasted front-end usability checks against database-enforced invariants (`NOT NULL`, `UNIQUE`, and `CHECK`) using the bookstore catalog as an example. I also analyzed the hazard of name-based `DELETE` filtering versus primary-key targeting (`product_id = 5`) and documented the preview-then-execute workflow that prevents accidental multi-row data loss.

**Code / query used (if applicable):**
```sql
-- Safe preview-then-execute pattern using primary key + database-level constraints:
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 5;
DELETE FROM products WHERE product_id = 5;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
**Reflection (172 words):**
For a campus bookstore system, I rely on application-level validation for immediate user feedback, such as formatting hints or friendly warning messages before a form submits. However, I always rely on database-level constraints to enforce core business invariants that can never be bypassed—even by direct SQL scripts or bulk imports. For example, in Task 4, adding NOT NULL on product_name, UNIQUE on sku, and CHECK (price > 0) inside MySQL guaranteed that no zero-peso item or duplicate stock code could ever corrupt the catalog regardless of how data entered the table. During Task 2, I observed the risk of name-based targeting versus primary-key targeting when deleting a test product: if an administrator ran DELETE FROM products WHERE product_name LIKE '%Eraser%' instead of targeting WHERE product_id = 5, any similarly named item like 'Whiteboard Eraser' would also be wiped out. The symptom would be unexpectedly losing multiple rows instead of one. I prevented this by previewing with SELECT WHERE product_id = 5 first and executing the DELETE strictly against the unique primary key.

**Reflection question:**
When would you trust the application form versus the database constraint to enforce a rule, and what single symptom would tell you the wrong layer was trusted?
I trust the application form for user-experience formatting and instant input feedback (such as highlighting empty fields before submission), while I trust database constraints for core data integrity rules like `UNIQUE` SKUs, `NOT NULL` names, and positive prices. The single unmistakable symptom that the wrong layer was trusted is finding invalid data—such as duplicate SKUs, `NULL` names, or `0.00` prices—stored inside the table after a bulk import, API call, or manual SQL query bypassed the front-end form.

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week10/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
