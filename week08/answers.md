# INFOMAN1 — Week 8 Lab Answers

Name: Erika Jazly Godoy
Student ID: 25101840
GitHub repo: https://github.com/erikajazly07/infoman1
Date submitted: December 15, 2026

**Dataset check:** `SELECT COUNT(*) FROM employee;` returned: **500**

## Task 1 — Pattern Matching Basics

**Approach / explanation:**
To match variable-length prefixes and suffixes in text columns, I used the `%` wildcard with `LIKE '%ez'` to find last names ending in `ez` (returning **161 rows**) and `LIKE 'Ma%'` to find first names starting with `Ma` (returning **112 rows**). For the fixed-length 5-character `emp_code` values, I used four underscore wildcards (`LIKE 'E____'`) to verify that all **500 rows** begin with `E` followed by exactly four characters, and `LIKE 'E_0__'` to isolate employees whose third character is `'0'` (returning **48 rows**).

**Code / query used (if applicable):**
```sql
-- 1.1 Last name ends in 'ez' (161 rows)
SELECT emp_id, first_name, last_name
FROM employee
WHERE last_name LIKE '%ez';

-- 1.2 First name starts with 'Ma' (112 rows)
SELECT emp_id, first_name, department
FROM employee
WHERE first_name LIKE 'Ma%';

-- 1.3a Proof of 5-character codes starting with 'E' (returns 500)
SELECT COUNT(*) AS matching_5char_E_codes
FROM employee
WHERE emp_code LIKE 'E____';

-- 1.3b Codes with '0' as the 3rd character (48 rows)
SELECT emp_code, first_name, last_name
FROM employee
WHERE emp_code LIKE 'E_0__';
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 1 Output](task1_output.png)

See `task1_output.png` and `lab8_queries.sql`. Row counts & query outputs:
- **Query 1.1 (`last_name LIKE '%ez'`):** **161 rows**
```text
+--------+------------+-----------+
| emp_id | first_name | last_name |
+--------+------------+-----------+
|      1 | Mario      | Gutierrez |
|      2 | Rico       | Jimenez   |
|     16 | Bianca     | Velasquez |
|     17 | Ana        | Gomez     |
|     21 | Mavis      | Perez     |
|     27 | Kevin      | Gomez     |
|     28 | Felix      | Gomez     |
|     29 | Gabriel    | Gomez     |
|     30 | Manuel     | Fernandez |
|     34 | Anna       | Gonzalez  |
+--------+------------+-----------+
... (161 rows total)
```
- **Query 1.2 (`first_name LIKE 'Ma%'`):** **112 rows**
```text
+--------+------------+-------------+
| emp_id | first_name | department  |
+--------+------------+-------------+
|      1 | Mario      | Sales       |
|      3 | Mavis      | Sales       |
|      5 | Manuel     | Sales       |
|      7 | Marlon     | Engineering |
|     13 | Marisol    | Finance     |
|     20 | Mae        | HR          |
|     21 | Mavis      | Support     |
|     22 | Mavis      | Finance     |
|     23 | Mario      | Sales       |
|     24 | Marlon     | Support     |
+--------+------------+-------------+
... (112 rows total)
```
- **Query 1.3a (`emp_code LIKE 'E____'`):** **500 rows**
```text
+------------------------+
| matching_5char_E_codes |
+------------------------+
|                    500 |
+------------------------+
1 row in set (0.00 sec)
```
- **Query 1.3b (`emp_code LIKE 'E_0__'`):** **48 rows**
```text
+----------+------------+------------+
| emp_code | first_name | last_name  |
+----------+------------+------------+
| E9042    | Isabel     | Cruz       |
| E1041    | John       | Navarro    |
| E9032    | Leo        | Tolentino  |
| E6062    | Jacob      | Morales    |
| E7043    | Matthew    | Jimenez    |
| E9045    | Vanessa    | Gutierrez  |
| E8035    | Matthew    | Soriano    |
| E6040    | Liam       | Mendoza    |
| E8095    | Maricel    | Dela Cruz  |
| E9020    | Olivia     | Pascual    |
| E2053    | Emma       | Perez      |
| E7064    | Oscar      | Perez      |
| E1003    | Lucia      | Velasquez  |
| E5060    | Oscar      | Castillo   |
| E1084    | Liam       | Salazar    |
| E9060    | Rico       | Rivera     |
| E6013    | Bianca     | Tan        |
| E4088    | Isabel     | Morales    |
| E4047    | Helen      | Pascual    |
| E4067    | Mario      | Lim        |
| E1080    | Yna        | Salazar    |
| E4039    | Hannah     | Navarro    |
| E2047    | Walter     | Ramos      |
| E2030    | Gabriel    | Morales    |
| E6077    | Maricel    | Villanueva |
| E3015    | Sara       | Aquino     |
| E3004    | Noel       | Gutierrez  |
| E3010    | Jacob      | Martinez   |
| E3059    | John       | Cruz       |
| E3069    | Hannah     | Ramirez    |
| E3051    | John       | Gomez      |
| E4005    | Carmen     | Tolentino  |
| E4078    | Dennis     | Martinez   |
| E1087    | Olivia     | Bautista   |
| E6025    | Carmen     | Mendoza    |
| E6085    | Lara       | Villanueva |
| E4091    | Maria      | Ortiz      |
| E1032    | Victor     | Domingo    |
| E2042    | Liam       | Navarro    |
| E7029    | Liam       | Mendoza    |
| E5065    | Mavis      | Santos     |
| E3072    | Marisol    | Mendoza    |
| E5047    | Matthew    | Reyes      |
| E8087    | Karen      | Chua       |
| E9080    | Victor     | Morales    |
| E3090    | Maria      | Rodriguez  |
| E8066    | Olivia     | Chua       |
| E3019    | Jose       | Martinez   |
+----------+------------+------------+
48 rows in set (0.00 sec)
```

**Reflection question:**
Why do we use the `%` wildcard instead of the `_` wildcard when searching for fields containing a specific keyword?
The `%` wildcard matches zero, one, or any number of characters, whereas `_` matches strictly **one** single character. Because keywords can appear anywhere inside strings of varying lengths with an unknown number of characters before or after them, `%keyword%` is required so MySQL matches regardless of character count.

## Task 2 — Basic Aggregation

**Approach / explanation:**
I ran whole-table aggregate functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) without a `GROUP BY` clause to compute company-wide payroll metrics across all 500 employees. Comparing `COUNT(*)` (**500**) against `COUNT(commission)` (**352**) reveals a gap of **148 employees** whose `commission` is `NULL` (non-commissioned roles such as Software Engineers, QA Analysts, Accountants, and HR Specialists). Because standard SQL arithmetic (`salary + NULL`) evaluates to `NULL`, I used `COALESCE(commission, 0)` inside `SUM(salary + COALESCE(commission, 0))` so non-commissioned employees contribute their full base salary rather than dropping out of the total compensation sum.

**Code / query used (if applicable):**
```sql
-- 2.1 Total employees vs. employees earning commission
SELECT COUNT(*) AS total_employees,
       COUNT(commission) AS employees_with_commission
FROM employee;

-- 2.2 Total monthly payroll
SELECT SUM(salary) AS total_monthly_payroll
FROM employee;

-- 2.3 Average salary, earliest hire date, and latest hire date
SELECT ROUND(AVG(salary), 2) AS avg_salary,
       MIN(hire_date) AS earliest_hire_date,
       MAX(hire_date) AS latest_hire_date
FROM employee;

-- 2.4 Total compensation treating NULL commission as 0
SELECT SUM(salary + COALESCE(commission, 0)) AS total_compensation
FROM employee;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 2 Output](task2_output.png)

See `task2_output.png` and `lab8_queries.sql`. Query outputs:
```text
+-----------------+---------------------------+
| total_employees | employees_with_commission |
+-----------------+---------------------------+
|             500 |                       352 |
+-----------------+---------------------------+
1 row in set (0.00 sec)

+-----------------------+
| total_monthly_payroll |
+-----------------------+
|           33282250.00 |
+-----------------------+
1 row in set (0.00 sec)

+------------+--------------------+------------------+
| avg_salary | earliest_hire_date | latest_hire_date |
+------------+--------------------+------------------+
|   66564.50 | 2015-01-03         | 2026-09-14       |
+------------+--------------------+------------------+
1 row in set (0.00 sec)

+--------------------+
| total_compensation |
+--------------------+
|        35387750.00 |
+--------------------+
1 row in set (0.00 sec)
```

**Reflection question:**
What is the difference between `COUNT(*)` and `COUNT(column_name)`?
`COUNT(*)` counts every row in the result set regardless of whether any columns contain `NULL` values, whereas `COUNT(column_name)` counts only rows where that specific column is **not `NULL`**. In this dataset, `COUNT(*)` returns `500`, while `COUNT(commission)` ignores the `148` `NULL` commission entries and returns `352`.

## Task 3 — Grouping Data

**Approach / explanation:**
In Query 3.1, I grouped the `employee` table by `department` to summarize each department's headcount (`COUNT(*)`), average salary (`ROUND(AVG(salary), 2)`), and number of unique roles (`COUNT(DISTINCT job_title)`), showing that each of the 5 departments has 3 distinct titles. In Query 3.2, I extended the `GROUP BY` clause to `department, job_title` so MySQL partitions rows into each `(department, job_title)` pair and counts the exact headcount across all 15 role combinations.

**Code / query used (if applicable):**
```sql
-- 3.1 Per-department headcount, average salary, and distinct job titles
SELECT department,
       COUNT(*) AS headcount,
       ROUND(AVG(salary), 2) AS avg_salary,
       COUNT(DISTINCT job_title) AS distinct_job_titles
FROM employee
GROUP BY department
ORDER BY department;

-- 3.2 Headcount per department and job_title combination
SELECT department,
       job_title,
       COUNT(*) AS headcount
FROM employee
GROUP BY department, job_title
ORDER BY department, job_title;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 3 Output](task3_output.png)

See `task3_output.png` and `lab8_queries.sql`. Query outputs:
```text
+-------------+-----------+------------+---------------------+
| department  | headcount | avg_salary | distinct_job_titles |
+-------------+-----------+------------+---------------------+
| Engineering |       125 |   75160.00 |                   3 |
| Finance     |        69 |   79513.04 |                   3 |
| HR          |        50 |   62610.00 |                   3 |
| Sales       |       144 |   71799.65 |                   3 |
| Support     |       112 |   44028.57 |                   3 |
+-------------+-----------+------------+---------------------+
5 rows in set (0.00 sec)

+-------------+----------------------+-----------+
| department  | job_title            | headcount |
+-------------+----------------------+-----------+
| Engineering | DevOps Engineer      |        42 |
| Engineering | QA Analyst           |        39 |
| Engineering | Software Engineer    |        44 |
| Finance     | Accountant           |        21 |
| Finance     | Finance Manager      |        24 |
| Finance     | Financial Analyst    |        24 |
| HR          | HR Manager           |        18 |
| HR          | HR Specialist        |        20 |
| HR          | Recruiter            |        12 |
| Sales       | Account Manager      |        50 |
| Sales       | Sales Manager        |        49 |
| Sales       | Sales Representative |        45 |
| Support     | Support Agent        |        40 |
| Support     | Support Lead         |        29 |
| Support     | Support Specialist   |        43 |
+-------------+----------------------+-----------+
15 rows in set (0.00 sec)
```

**Reflection question:**
Why is it generally invalid to include columns in the `SELECT` list that are not in the `GROUP BY` clause, unless they are inside an aggregate function?
When `GROUP BY` collapses multiple rows into a single summary row per group, a non-grouped, unaggregated column could hold many different values across the rows inside that group, creating an ambiguous result. Requiring every selected column to either appear in `GROUP BY` (guaranteeing one shared value per group) or inside an aggregate function like `AVG()` or `COUNT()` ensures a deterministic single value per output row.

## Task 4 — Advanced Filtering with HAVING

**Approach / explanation:**
After inspecting the Task 3.1 department averages (`Finance: 79513.04`, `Engineering: 75160.00`, `Sales: 71799.65`, `HR: 62610.00`, `Support: 44028.57`), I chose a threshold of **`70000`** (`HAVING AVG(salary) > 70000`) because it cleanly separates the three higher-paid technical/revenue departments (all above ₱71,000) from HR and Support (both below ₱63,000). For Query 4.2, I combined row-level filtering (`WHERE status = 'Active'`) before grouping with group-level filtering (`HAVING COUNT(*) > 50`) after grouping to identify the 4 departments with more than 50 active employees.

**Code / query used (if applicable):**
```sql
-- 4.1 Departments with average salary exceeding 70,000.00
SELECT department,
       ROUND(AVG(salary), 2) AS avg_salary
FROM employee
GROUP BY department
HAVING AVG(salary) > 70000
ORDER BY avg_salary DESC;

-- 4.2 Active employees only: departments with more than 50 active staff
SELECT department,
       COUNT(*) AS active_headcount
FROM employee
WHERE status = 'Active'
GROUP BY department
HAVING COUNT(*) > 50
ORDER BY active_headcount DESC;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 4 Output](task4_output.png)

See `task4_output.png` and `lab8_queries.sql`. Query outputs:
```text
+-------------+------------+
| department  | avg_salary |
+-------------+------------+
| Finance     |   79513.04 |
| Engineering |   75160.00 |
| Sales       |   71799.65 |
+-------------+------------+
3 rows in set (0.00 sec)

+-------------+------------------+
| department  | active_headcount |
+-------------+------------------+
| Sales       |              116 |
| Engineering |              104 |
| Support     |               99 |
| Finance     |               52 |
+-------------+------------------+
4 rows in set (0.00 sec)
```
- **Why `HAVING` was required in 4.1:** `WHERE` filters individual rows *before* `GROUP BY` runs, so it cannot evaluate group-level aggregate functions like `AVG(salary)`; `HAVING` is required because it executes *after* `GROUP BY` computes each department's average.
- **Why `HAVING` was required in 4.2:** While `WHERE status = 'Active'` filters individual employee rows prior to grouping, `HAVING COUNT(*) > 50` is required afterward to filter out entire department groups whose aggregated active headcount is 50 or fewer.

**Reflection question:**
Why must we use the `HAVING` clause here instead of the `WHERE` clause to filter by the average value?
In SQL's logical execution order, `WHERE` runs before `GROUP BY` and operates on single rows, meaning aggregate calculations like `AVG(salary)` do not exist yet when `WHERE` is evaluated. `HAVING` runs after `GROUP BY` and aggregation are complete, allowing MySQL to test conditions against each group's computed `AVG(salary)`.

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week08/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
