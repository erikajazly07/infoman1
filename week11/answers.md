# INFOMAN1 — Week 11 Lab Answers

Name: Erika Jazly Godoy
Student ID: 25101840
GitHub repo: https://github.com/erikajazly07/infoman1
Date submitted: December 15, 2026

## Task 1 — Diagnose the Anomalies

**Approach / explanation:**
Using only `SELECT` queries against `student_enrollment`, I diagnosed all three data anomalies caused by mixing student, course, department, and enrollment facts inside a single unnormalized table:
- **Update anomaly:** All **3 rows** carry `dept_id = 'D01'` and `department_name = 'Computing Studies'`, so renaming that department requires updating all 3 rows (and missing even one creates inconsistent department names). *Structural cause:* Department attributes are repeated across every enrollment row instead of being stored once in a dedicated department entity.
- **Insert anomaly:** Querying `WHERE course_id = 'IT103'` returns an empty set because `student_enrollment` has no primary key and mixes course registration with student enrollment, forcing you to invent fake `NULL` student and grade placeholders just to record a new course (`IT103`, Intro to Networks, `D01`). *Structural cause:* Course metadata cannot exist independently because course attributes are bundled directly into a student-enrollment table.
- **Delete anomaly:** Querying `WHERE course_id = 'IT102'` returns only **1 row** (`Ana Cruz`), meaning deleting Ana's enrollment in `IT102` simultaneously erases the only record that course `IT102` (`Web Development`) exists. *Structural cause:* Standalone course facts are stored exclusively inside individual student enrollment rows rather than a separate courses table.

**Code / query used (if applicable):**
```sql
-- 1A. Update anomaly (3 rows repeat D01 / Computing Studies)
SELECT student_id, student_name, course_id, dept_id, department_name
FROM student_enrollment
WHERE dept_id = 'D01';

-- 1B. Insert anomaly (IT103 cannot be stored without a student row)
SELECT student_id, course_id, course_title, dept_id
FROM student_enrollment
WHERE course_id = 'IT103';

-- 1C. Delete anomaly (only Ana Cruz holds IT102)
SELECT student_id, student_name, course_id, course_title, dept_id, department_name
FROM student_enrollment
WHERE course_id = 'IT102';
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 1 Output](task1_output.png)

See `task1_output.png` and `lab11_queries.sql`. Console outputs:
- **1A (`dept_id = 'D01'` — 3 rows affected by any department rename):**
```text
+------------+--------------+-----------+---------+-------------------+
| student_id | student_name | course_id | dept_id | department_name   |
+------------+--------------+-----------+---------+-------------------+
|        101 | Ana Cruz     | IT101     | D01     | Computing Studies |
|        102 | Ben Lim      | IT101     | D01     | Computing Studies |
|        101 | Ana Cruz     | IT102     | D01     | Computing Studies |
+------------+--------------+-----------+---------+-------------------+
3 rows in set (0.00 sec)
```
- **1B (`course_id = 'IT103'` — `Empty set (0.00 sec)`):** Cannot insert `(NULL, NULL, NULL, 'IT103', 'Intro to Networks', 'D01', 'Computing Studies', NULL)` without fabricating fake `NULL` student fields.
- **1C (`course_id = 'IT102'` — 1 row; deleting Ana's row wipes out `IT102`):**
```text
+------------+--------------+-----------+-----------------+---------+-------------------+
| student_id | student_name | course_id | course_title    | dept_id | department_name   |
+------------+--------------+-----------+-----------------+---------+-------------------+
|        101 | Ana Cruz     | IT102     | Web Development | D01     | Computing Studies |
+------------+--------------+-----------+-----------------+---------+-------------------+
1 row in set (0.00 sec)
```

**Reflection question:**
Which of the three anomalies surprised you most in the seed table, and what single structural fact causes all three?
The delete anomaly is the most surprising because dropping a single student's enrollment (`Ana Cruz` in `IT102`) silently destroys master catalog knowledge that `Web Development` exists at all. All three anomalies stem from one single structural flaw: **storing multiple distinct entities (students, courses, departments, and enrollments) inside a single combined table** rather than separating each entity by its own primary key.

## Task 2 — Reach First Normal Form

**Approach / explanation:**
To bring the table into First Normal Form (1NF), I dropped the multi-valued `enrolled_courses` string column (`'IT101, IT102'`) so each row represents one atomic `(student_id, course_id)` enrollment pair, and defined a composite `PRIMARY KEY (student_id, course_id)` for dependable row identity. However, 1NF deliberately leaves **partial and transitive redundancy** behind: `student_name` still repeats for every course Ana takes, `course_title` still repeats for every student in `IT101`, and `dept_id`/`department_name` still repeat on every row (which Tasks 3 and 4 resolve).

**Code / query used (if applicable):**
```sql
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
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 2 Output](task2_output.png)

See `task2_output.png` and `lab11_queries.sql`. Atomic 1NF `SELECT` output:
```text
+------------+--------------+-----------+------------------+---------+-------------------+-------+
| student_id | student_name | course_id | course_title     | dept_id | department_name   | grade |
+------------+--------------+-----------+------------------+---------+-------------------+-------+
|        101 | Ana Cruz     | IT101     | Database Systems | D01     | Computing Studies |  1.50 |
|        101 | Ana Cruz     | IT102     | Web Development  | D01     | Computing Studies |  1.25 |
|        102 | Ben Lim      | IT101     | Database Systems | D01     | Computing Studies |  1.75 |
+------------+--------------+-----------+------------------+---------+-------------------+-------+
3 rows in set (0.00 sec)
```

**Reflection question:**
Why does splitting the multi-valued cell still leave student names repeating, and which normal form removes that next?
1NF only requires atomic single values per cell and a valid primary key; because `Ana Cruz` is enrolled in two courses (`IT101` and `IT102`), she occupies two distinct `(student_id, course_id)` rows, so her `student_name` still repeats across both rows. **Second Normal Form (2NF)** removes that repetition next by splitting out attributes that depend on only part of the composite key (`student_id -> student_name`).

## Task 3 — Reach Second Normal Form

**Approach / explanation:**
In `enrollment_1nf`, the composite primary key is **`(student_id, course_id)`**, and the functional dependencies are:
1. `student_id -> student_name` *(partial dependency on `student_id`)*
2. `course_id -> course_title, dept_id, department_name` *(partial dependency on `course_id`)*
3. `(student_id, course_id) -> grade` *(full dependency on the entire composite key)*

I split the partial dependencies into `students_2nf` and `courses_2nf`, kept `(student_id, course_id, grade)` in `enrollments_2nf` (because a grade belongs to a specific student taking a specific course, not to the student alone or the course alone), and verified with a 3-table `JOIN` that the original 3-row report reconstructs losslessly.

**Code / query used (if applicable):**
```sql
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

-- Reconstructing join proving zero data loss:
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
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 3 Output](task3_output.png)

See `task3_output.png` and `lab11_queries.sql`. Reconstructing 3-table `JOIN` output:
```text
+------------+--------------+-----------+------------------+---------+-------------------+-------+
| student_id | student_name | course_id | course_title     | dept_id | department_name   | grade |
+------------+--------------+-----------+------------------+---------+-------------------+-------+
|        101 | Ana Cruz     | IT101     | Database Systems | D01     | Computing Studies |  1.50 |
|        101 | Ana Cruz     | IT102     | Web Development  | D01     | Computing Studies |  1.25 |
|        102 | Ben Lim      | IT101     | Database Systems | D01     | Computing Studies |  1.75 |
+------------+--------------+-----------+------------------+---------+-------------------+-------+
3 rows in set (0.00 sec)
```

**Reflection question:**
How do you tell that student name depends on part of the key while grade depends on the whole key?
If you know only `student_id = 101`, `student_name` is already uniquely determined (`Ana Cruz`) regardless of which course she takes, proving it depends on just part of `(student_id, course_id)`. By contrast, knowing only `student_id = 101` (`1.50` vs. `1.25`) or only `course_id = 'IT101'` (`1.50` vs. `1.75`) is not enough to identify a single grade—you need **both** `student_id` and `course_id` together.

## Task 4 — Reach Third Normal Form

**Approach / explanation:**
In `courses_2nf`, `department_name` depends on `dept_id`, which in turn depends on the primary key `course_id`, creating the transitive dependency **`course_id -> dept_id -> department_name`**. I extracted `departments (dept_id, department_name)` and reduced `courses` to `(course_id, course_title, dept_id)` with a foreign key referencing `departments(dept_id)`. Running the normalization decision path across all four final tables confirms every table is in **3NF**:
- **`departments (dept_id PK, department_name)`:** Atomic cells (1NF) -> Single-column PK, no partial dependencies (2NF) -> `department_name` depends directly on `dept_id`, no transitive dependencies -> **Verdict: 3NF**.
- **`students (student_id PK, student_name)`:** Atomic cells (1NF) -> Single-column PK, no partial dependencies (2NF) -> `student_name` depends directly on `student_id`, no transitive dependencies -> **Verdict: 3NF**.
- **`courses (course_id PK, course_title, dept_id FK)`:** Atomic cells (1NF) -> Single-column PK, no partial dependencies (2NF) -> Both `course_title` and `dept_id` depend directly on `course_id` with no non-key-to-non-key dependency -> **Verdict: 3NF**.
- **`enrollments (student_id PK/FK, course_id PK/FK, grade)`:** Atomic cells (1NF) -> `grade` depends on the full composite key `(student_id, course_id)` (2NF) -> Only one non-key attribute (`grade`), so no transitive dependency is possible -> **Verdict: 3NF**.

**Code / query used (if applicable):**
```sql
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

-- Final 4-table JOIN rebuilding complete report:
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
```

**Evidence (screenshot filename, output, or file reference in this folder):**
![Task 4 Output](task4_output.png)

See `task4_output.png` and `lab11_queries.sql`. Final 4-table `JOIN` output:
```text
+------------+--------------+-----------+------------------+-------------------+-------+
| student_id | student_name | course_id | course_title     | department_name   | grade |
+------------+--------------+-----------+------------------+-------------------+-------+
|        101 | Ana Cruz     | IT101     | Database Systems | Computing Studies |  1.50 |
|        101 | Ana Cruz     | IT102     | Web Development  | Computing Studies |  1.25 |
|        102 | Ben Lim      | IT101     | Database Systems | Computing Studies |  1.75 |
+------------+--------------+-----------+------------------+-------------------+-------+
3 rows in set (0.00 sec)
```

**Reflection question:**
What makes the department name indirectly dependent, and how does the final four-table join prove nothing was lost?
`department_name` is indirectly (transitively) dependent on `course_id` because `course_id` determines `dept_id`, and `dept_id` (a non-key attribute in `courses_2nf`) determines `department_name`. The final four-table `JOIN` across `enrollments`, `students`, `courses`, and `departments` returns the exact original 3 enrollment rows with every student name, course title, department name, and grade intact—proving a lossless decomposition.

## Task 5 — Reflection

**Approach / explanation:**
To synthesize the normalization lifecycle from Tasks 1–4, I contrasted full 3NF transactional design against intentional denormalization for immutable historical reporting using the campus enrollment schema. I also documented the exact key-dropping error that breaks foreign-key joins during a 2NF-to-3NF split and how retaining `dept_id` in `courses` preserves lossless reconstruction.

**Code / query used (if applicable):**
```sql
-- Retaining dept_id as a foreign key in courses preserves the lossless 3NF link:
SELECT s.student_name, c.course_title, d.department_name, e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN departments d ON c.dept_id = d.dept_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
**Reflection (165 words):**
For a campus enrollment system, I normalize transactional tables to 3NF whenever data integrity and frequent updates matter—such as splitting students, courses, departments, and enrollments in Tasks 3 and 4 so renaming Computing Studies updates one row in departments instead of risking partial updates across thousands of grade rows. Conversely, I leave controlled denormalized repetition only in read-heavy historical snapshots or official transcripts—for instance, archiving the course title and grade as issued at semester close so future catalog renames do not alter past academic records. During Task 3, I observed what happens when a split drops a linking key: omitting dept_id from courses_2nf when moving department_name into departments broke the relationship between courses and departments. The symptom was having no join condition left to connect courses to departments, forcing an accidental cross join or failing to reconstruct the report. I fixed it by keeping dept_id as a foreign key in courses referencing departments(dept_id), proving that foreign-key repetition is required structural glue rather than bad redundancy.

**Reflection question:**
When would you keep some denormalized repetition on purpose, and what single symptom tells you a split dropped a key?
I would keep denormalized repetition on purpose in archived historical snapshots or analytical reporting tables (such as freezing a student's course title and department name on an issued semester transcript so future catalog edits do not rewrite history). The single unmistakable symptom that a split dropped a key is having no matching foreign-key column left to join the two separated tables on—resulting in an unknown column error or an accidental Cartesian product when attempting to reconstruct the original report.

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week11/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
