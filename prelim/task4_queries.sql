-- ============================================================================
-- INFOMAN1 Prelim Lab Exam - Task 4: Sample Data Queries (Week 5)
-- Database: toolshare_prelim
-- ============================================================================

USE toolshare_prelim;

-- Query 1: List the names and categories of all tools in the "Power Tools" category.
SELECT tool_name, category
FROM tool
WHERE category = 'Power Tools';

/* Expected Result (3 rows):
+----------------+-------------+
| tool_name      | category    |
+----------------+-------------+
| Cordless Drill | Power Tools |
| Circular Saw   | Power Tools |
| Angle Grinder  | Power Tools |
+----------------+-------------+
*/

-- Query 2: Find all members who joined after January 1, 2025.
SELECT member_id, member_name, phone, join_date
FROM member
WHERE join_date > '2025-01-01';

/* Expected Result (4 rows):
+-----------+-------------+-------------+------------+
| member_id | member_name | phone       | join_date  |
+-----------+-------------+-------------+------------+
|         2 | Jose Rizal  | 09179876543 | 2025-02-10 |
|         3 | Ana Reyes   | 09172223333 | 2025-06-01 |
|         5 | Liza Gomez  | 09175556666 | 2025-01-15 |
|         6 | Kevin Lim   | 09176667777 | 2025-08-05 |
+-----------+-------------+-------------+------------+
*/

-- Query 3: Show all borrowing records currently on loan (return_date IS NULL).
SELECT borrow_id, member_id, tool_id, borrow_date, return_date
FROM borrowing
WHERE return_date IS NULL;

/* Expected Result (2 rows):
+-----------+-----------+---------+-------------+-------------+
| borrow_id | member_id | tool_id | borrow_date | return_date |
+-----------+-----------+---------+-------------+-------------+
|         2 |         1 |       2 | 2025-09-12  | NULL        |
|         3 |         2 |       7 | 2025-09-05  | NULL        |
+-----------+-----------+---------+-------------+-------------+
*/

-- Query 4: List all borrowing records for one specific member ID (member_id = 1, Maria Santos).
SELECT borrow_id, member_id, tool_id, borrow_date, return_date
FROM borrowing
WHERE member_id = 1;

/* Expected Result (2 rows):
+-----------+-----------+---------+-------------+-------------+
| borrow_id | member_id | tool_id | borrow_date | return_date |
+-----------+-----------+---------+-------------+-------------+
|         1 |         1 |       1 | 2025-09-01  | 2025-09-10  |
|         2 |         1 |       2 | 2025-09-12  | NULL        |
+-----------+-----------+---------+-------------+-------------+
*/

-- Query 5: List all tools purchased before January 1, 2024.
SELECT tool_id, tool_name, category, purchase_date, location_code
FROM tool
WHERE purchase_date < '2024-01-01';

/* Expected Result (3 rows):
+---------+----------------+-------------+---------------+---------------+
| tool_id | tool_name      | category    | purchase_date | location_code |
+---------+----------------+-------------+---------------+---------------+
|       1 | Cordless Drill | Power Tools | 2023-05-10    | A3            |
|       2 | Circular Saw   | Power Tools | 2023-08-22    | A3            |
|       4 | Garden Shovel  | Garden      | 2023-12-01    | B1            |
+---------+----------------+-------------+---------------+---------------+
*/
