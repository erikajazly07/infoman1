-- ============================================================================
-- INFOMAN1 - Lab 7: Performance Task Using SQL 3 (Functions, Aliases & Filtering)
-- Database: university_db
-- ============================================================================

USE university_db;

-- ----------------------------------------------------------------------------
-- Task 1: Complex Student Roster
-- Criteria:
--   1. Major in 'Computer Science' or 'Information Technology' (IN)
--   2. Last name starts with 'S' (LIKE)
--   3. NOT enrolled in the 'Online' section (NOT)
-- ----------------------------------------------------------------------------
SELECT first_name, last_name, major
FROM students
WHERE major IN ('Computer Science', 'Information Technology')
  AND last_name LIKE 'S%'
  AND NOT section = 'Online';

-- ----------------------------------------------------------------------------
-- Task 2: Formatting Employee Data
-- Format: "J. Smith ($55001)" aliased as `Instructor Details`, limited to 5 rows
-- ----------------------------------------------------------------------------
SELECT CONCAT(LEFT(first_name, 1), '. ', last_name, ' ($', ROUND(salary), ')') AS `Instructor Details`
FROM instructors
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Task 3: Project Deadline Analysis
-- Calculate days between assigned_date and due_date as Days_To_Complete,
-- filter > 14 days, sort longest to shortest (DESC)
-- ----------------------------------------------------------------------------
SELECT assignment_name,
       DATEDIFF(due_date, assigned_date) AS Days_To_Complete
FROM assignments
WHERE DATEDIFF(due_date, assigned_date) > 14
ORDER BY Days_To_Complete DESC;

-- ----------------------------------------------------------------------------
-- Task 4: Comprehensive Data Audit
-- Criteria:
--   (course_description IS NULL OR credits BETWEEN 4 AND 6)
--   AND course_code LIKE '%ADV%'
-- Ordered alphabetically by course_name
-- ----------------------------------------------------------------------------
SELECT course_code, course_name, credits
FROM courses
WHERE (course_description IS NULL OR credits BETWEEN 4 AND 6)
  AND course_code LIKE '%ADV%'
ORDER BY course_name ASC;
