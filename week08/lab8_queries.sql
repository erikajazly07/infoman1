-- ============================================================================
-- INFOMAN1 - Lab 8: Employee Payroll Query Lab
-- Database: infoman1_week8 (500 rows in employee)
-- ============================================================================

USE infoman1_week8;

-- Verify dataset row count (must return 500)
SELECT COUNT(*) AS total_rows FROM employee;

-- ----------------------------------------------------------------------------
-- Task 1: Pattern Matching (LIKE, %, _)
-- ----------------------------------------------------------------------------
-- 1.1 Employees whose last name ends in 'ez' (161 rows)
SELECT emp_id, first_name, last_name
FROM employee
WHERE last_name LIKE '%ez';

-- 1.2 Employees whose first name starts with 'Ma' (112 rows)
SELECT emp_id, first_name, department
FROM employee
WHERE first_name LIKE 'Ma%';

-- 1.3a Proof that all 500 emp_code values match 5 chars starting with 'E'
SELECT COUNT(*) AS matching_5char_E_codes
FROM employee
WHERE emp_code LIKE 'E____';

-- 1.3b Employees whose emp_code has '0' as the 3rd character (48 rows)
SELECT emp_code, first_name, last_name
FROM employee
WHERE emp_code LIKE 'E_0__';

-- ----------------------------------------------------------------------------
-- Task 2: Basic Aggregation & NULL Handling
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- Task 3: Grouping Data
-- ----------------------------------------------------------------------------
-- 3.1 Headcount, average salary, and distinct job titles per department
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

-- ----------------------------------------------------------------------------
-- Task 4: Advanced Filtering with HAVING
-- ----------------------------------------------------------------------------
-- 4.1 Departments whose average salary exceeds 70,000.00
SELECT department,
       ROUND(AVG(salary), 2) AS avg_salary
FROM employee
GROUP BY department
HAVING AVG(salary) > 70000
ORDER BY avg_salary DESC;

-- 4.2 Departments with more than 50 Active employees
SELECT department,
       COUNT(*) AS active_headcount
FROM employee
WHERE status = 'Active'
GROUP BY department
HAVING COUNT(*) > 50
ORDER BY active_headcount DESC;
