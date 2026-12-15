# INFOMAN1 â€” Week 7 Lab Answers


## Task 1 â€” Complex Student Roster

**Approach / explanation:**
To filter the `students` table accurately, I combined three conditions in the `WHERE` clause using `AND` so that every condition must evaluate to true. I used `IN ('Computer Science', 'Information Technology')` to match either target major, `LIKE 'S%'` to match last names starting with the letter `S`, and `NOT section = 'Online'` to exclude students enrolled in the Online section (such as Miguel Santos and Anna Smith).

**Code / query used (if applicable):**
```sql
SELECT first_name, last_name, major
FROM students
WHERE major IN ('Computer Science', 'Information Technology')
  AND last_name LIKE 'S%'
  AND NOT section = 'Online';
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 1 Output](task1_output.png)

See `task1_output.png` (and `lab7_queries.sql`). Console output:
```text
+------------+-----------+------------------------+
| first_name | last_name | major                  |
+------------+-----------+------------------------+
| Sofia      | Santos    | Computer Science       |
| Samuel     | Santiago  | Information Technology |
| Sarah      | Sy        | Computer Science       |
| Daniel     | Serrano   | Information Technology |
| Liza       | Soberano  | Computer Science       |
+------------+-----------+------------------------+
5 rows in set (0.00 sec)
```

**Reflection question:**
Why is it often better to use the `IN` operator rather than chaining multiple `OR` conditions when filtering by a specific list of values?
Using `IN` makes the SQL statement much cleaner, shorter, and easier to read or maintain when adding or removing values from the list. It also eliminates the risk of operator-precedence bugs where chained `OR` clauses accidentally break surrounding `AND` conditions if parentheses are forgotten, and MySQL's query optimizer can efficiently sort and binary-search an `IN` value list.

---

## Task 2 â€” Formatting Employee Data

**Approach / explanation:**
I used `LEFT(first_name, 1)` (which works identically to `SUBSTRING(first_name, 1, 1)`) to extract the instructor's first initial, and `ROUND(salary)` to round their decimal salary to the nearest whole number. I combined these pieces with periods, spaces, and parentheses using `CONCAT(...)`, aliased the resulting column as `` `Instructor Details` ``, and restricted the output to the first five rows using `LIMIT 5`.

**Code / query used (if applicable):**
```sql
SELECT CONCAT(LEFT(first_name, 1), '. ', last_name, ' ($', ROUND(salary), ')') AS `Instructor Details`
FROM instructors
LIMIT 5;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
Textual output of the first 5 rows (also included in `lab7_queries.sql`):
```text
+--------------------+
| Instructor Details |
+--------------------+
| J. Smith ($55001)  |
| M. Santos ($62500) |
| R. Johnson ($49000)|
| A. Reyes ($71250)  |
| P. Cruz ($47000)   |
+--------------------+
5 rows in set (0.00 sec)
```

**Reflection question:**
How do string functions like `CONCAT` affect the performance of a query compared to retrieving raw columns and formatting them in the application layer (e.g., in Java or Python)?
Applying string functions like `CONCAT` in the `SELECT` list adds CPU overhead on the database server for every returned row and prevents the database from using an index directly on the formatted expression if it is later used in filtering or sorting. In high-traffic applications, retrieving raw columns and formatting display strings in the application layer (such as Java or Python) offloads presentation work from the single database server to horizontally scalable app servers and keeps returned data reusable across different UI formats.

---

## Task 3 â€” Project Deadline Analysis

**Approach / explanation:**
I used `DATEDIFF(due_date, assigned_date)` to compute the exact number of days between when an assignment was given and when it is due, aliasing that expression as `Days_To_Complete`. In the `WHERE` clause, I filtered out assignments with 14 or fewer days (`DATEDIFF(due_date, assigned_date) > 14`), and then sorted the remaining rows in descending order (`ORDER BY Days_To_Complete DESC`) so the longest duration appears first.

**Code / query used (if applicable):**
```sql
SELECT assignment_name,
       DATEDIFF(due_date, assigned_date) AS Days_To_Complete
FROM assignments
WHERE DATEDIFF(due_date, assigned_date) > 14
ORDER BY Days_To_Complete DESC;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 3 Output](task3_output.png)

See `task3_output.png` (and `lab7_queries.sql`). Console output:
```text
+----------------------+------------------+
| assignment_name      | Days_To_Complete |
+----------------------+------------------+
| Capstone Proposal    |               44 |
| Midterm Lab Report   |               25 |
| Normalization Case   |               21 |
| SQL Basics Worksheet |               20 |
+----------------------+------------------+
4 rows in set (0.00 sec)
```

**Reflection question:**
Why is column aliasing particularly important when using mathematical or date functions in the `SELECT` clause?
Without an alias, MySQL names the output column after the raw formula itself (such as `DATEDIFF(due_date, assigned_date)`), which is cluttered and hard to read in reports or application code. Giving the calculated expression a clean alias like `Days_To_Complete` makes the result set self-documenting, allows `ORDER BY` clauses to reference the computed value cleanly, and provides a predictable field name for downstream applications or APIs.

---

## Task 4 â€” Comprehensive Data Audit

**Approach / explanation:**
To audit advanced courses (`course_code LIKE '%ADV%'`) that either lack a description (`course_description IS NULL`) or carry between 4 and 6 credits (`credits BETWEEN 4 AND 6`), I wrapped the `OR` condition inside parentheses before combining it with `AND course_code LIKE '%ADV%'`. Finally, I sorted the matching records alphabetically by course title using `ORDER BY course_name ASC`.

**Code / query used (if applicable):**
```sql
SELECT course_code, course_name, credits
FROM courses
WHERE (course_description IS NULL OR credits BETWEEN 4 AND 6)
  AND course_code LIKE '%ADV%'
ORDER BY course_name ASC;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 4 Output](task4_output.png)

See `task4_output.png` (and `lab7_queries.sql`). Console output:
```text
+-------------+----------------------------+---------+
| course_code | course_name                | credits |
+-------------+----------------------------+---------+
| CS-ADV305   | Advanced Algorithms        |       4 |
| CS-ADV400   | Advanced Capstone Project  |       6 |
| CS-ADV101   | Advanced Database Systems  |       5 |
| IT-ADV210   | Advanced Networking        |       3 |
| ENG-ADV110  | Advanced Technical Writing |       2 |
| IT-ADV150   | Advanced Web Development   |       6 |
+-------------+----------------------------+---------+
6 rows in set (0.00 sec)
```

**Reflection question:**
Explain how MySQL evaluates the expression `A OR B AND C`. How did you use parentheses (if you did) to ensure your query filtered the exact data requested in the instructions?
In SQL operator precedence, `AND` binds tighter than `OR`, so MySQL evaluates `A OR B AND C` as `A OR (B AND C)`. Without parentheses, `course_description IS NULL OR credits BETWEEN 4 AND 6 AND course_code LIKE '%ADV%'` would return **any** course with a `NULL` description regardless of whether its course code contained `'ADV'` (for example, falsely returning `CS-101` *Introduction to Computing*). By wrapping `(course_description IS NULL OR credits BETWEEN 4 AND 6)` in parentheses, I forced MySQL to evaluate the `OR` condition first and then require `course_code LIKE '%ADV%'` on every matched row.

---

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week7/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
