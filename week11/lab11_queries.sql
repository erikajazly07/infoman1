-- ============================================================================
-- INFOMAN1 - Lab 11: Database Normalization
-- Database: infoman1_normalization
-- ============================================================================

CREATE DATABASE IF NOT EXISTS infoman1_normalization;
USE infoman1_normalization;

DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS enrollments_2nf;
DROP TABLE IF EXISTS courses_2nf;
DROP TABLE IF EXISTS students_2nf;
DROP TABLE IF EXISTS enrollment_1nf;
DROP TABLE IF EXISTS student_enrollment;

-- Seed table (denormalized)
CREATE TABLE student_enrollment (
    student_id INT,
    student_name VARCHAR(100),
    enrolled_courses VARCHAR(200),
    course_id VARCHAR(10),
    course_title VARCHAR(100),
    dept_id VARCHAR(10),
    department_name VARCHAR(100),
    grade DECIMAL(4,2)
);

INSERT INTO student_enrollment VALUES
(101, 'Ana Cruz', 'IT101, IT102', 'IT101', 'Database Systems', 'D01', 'Computing Studies', 1.50),
(102, 'Ben Lim', 'IT101', 'IT101', 'Database Systems', 'D01', 'Computing Studies', 1.75),
(101, 'Ana Cruz', 'IT101, IT102', 'IT102', 'Web Development', 'D01', 'Computing Studies', 1.25);

-- ----------------------------------------------------------------------------
-- Task 1: Diagnose the Anomalies (Using ONLY SELECT queries)
-- ----------------------------------------------------------------------------
-- 1A. Update anomaly: shows all 3 rows carry D01; renaming Computing Studies must update 3 rows
SELECT student_id, student_name, course_id, dept_id, department_name
FROM student_enrollment
WHERE dept_id = 'D01';

-- 1B. Insert anomaly: IT103 has 0 rows; storing it without a student forces fake NULL student_id/grade
SELECT student_id, course_id, course_title, dept_id
FROM student_enrollment
WHERE course_id = 'IT103';

-- 1C. Delete anomaly: IT102 exists in only 1 row (Ana Cruz), so deleting her enrollment erases IT102
SELECT student_id, student_name, course_id, course_title, dept_id, department_name
FROM student_enrollment
WHERE course_id = 'IT102';

-- ----------------------------------------------------------------------------
-- Task 2: Reach First Normal Form (1NF)
-- Eliminates multi-valued enrolled_courses and assigns composite PRIMARY KEY
-- ----------------------------------------------------------------------------
CREATE TABLE enrollment_1nf (
    student_id INT NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    course_title VARCHAR(100) NOT NULL,
    dept_id VARCHAR(10) NOT NULL,
    department_name VARCHAR(100) NOT NULL,
    grade DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO enrollment_1nf (student_id, student_name, course_id, course_title, dept_id, department_name, grade)
SELECT DISTINCT student_id, student_name, course_id, course_title, dept_id, department_name, grade
FROM student_enrollment;

SELECT * FROM enrollment_1nf ORDER BY student_id, course_id;

-- ----------------------------------------------------------------------------
-- Task 3: Reach Second Normal Form (2NF)
-- Splits out partial dependencies: student_id -> student_name and course_id -> course facts
-- ----------------------------------------------------------------------------
CREATE TABLE students_2nf (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL
);

CREATE TABLE courses_2nf (
    course_id VARCHAR(10) PRIMARY KEY,
    course_title VARCHAR(100) NOT NULL,
    dept_id VARCHAR(10) NOT NULL,
    department_name VARCHAR(100) NOT NULL
);

CREATE TABLE enrollments_2nf (
    student_id INT NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    grade DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES students_2nf(student_id),
    FOREIGN KEY (course_id) REFERENCES courses_2nf(course_id)
);

INSERT INTO students_2nf (student_id, student_name)
SELECT DISTINCT student_id, student_name FROM enrollment_1nf;

INSERT INTO courses_2nf (course_id, course_title, dept_id, department_name)
SELECT DISTINCT course_id, course_title, dept_id, department_name FROM enrollment_1nf;

INSERT INTO enrollments_2nf (student_id, course_id, grade)
SELECT student_id, course_id, grade FROM enrollment_1nf;

-- Reconstructing wide report via 3-table JOIN
SELECT s.student_id,
       s.student_name,
       c.course_id,
       c.course_title,
       c.dept_id,
       c.department_name,
       e.grade
FROM enrollments_2nf e
JOIN students_2nf s ON e.student_id = s.student_id
JOIN courses_2nf c ON e.course_id = c.course_id
ORDER BY s.student_id, c.course_id;

-- ----------------------------------------------------------------------------
-- Task 4: Reach Third Normal Form (3NF)
-- Removes transitive dependency: course_id -> dept_id -> department_name
-- ----------------------------------------------------------------------------
CREATE TABLE departments (
    dept_id VARCHAR(10) PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL
);

CREATE TABLE courses (
    course_id VARCHAR(10) PRIMARY KEY,
    course_title VARCHAR(100) NOT NULL,
    dept_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE enrollments (
    student_id INT NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    grade DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO departments (dept_id, department_name)
SELECT DISTINCT dept_id, department_name FROM courses_2nf;

INSERT INTO students (student_id, student_name)
SELECT student_id, student_name FROM students_2nf;

INSERT INTO courses (course_id, course_title, dept_id)
SELECT course_id, course_title, dept_id FROM courses_2nf;

INSERT INTO enrollments (student_id, course_id, grade)
SELECT student_id, course_id, grade FROM enrollments_2nf;

-- Final 4-table JOIN rebuilding complete 3NF report
SELECT s.student_id,
       s.student_name,
       c.course_id,
       c.course_title,
       d.department_name,
       e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN departments d ON c.dept_id = d.dept_id
ORDER BY s.student_id, c.course_id;
