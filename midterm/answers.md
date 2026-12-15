# INFOMAN1 — Midterm Practical Assessment: Answer Document

**Name:** Erika Jazly Godoy  
**Student ID:** 25101840  
**Repository URL:** https://github.com/erikajazly07/infoman1  
**Date Submitted:** December 15, 2026  

---

## Task 1: Normalization Audit & 3NF Decomposition

### Approach
I inspected the 7 seed rows in `event_booking_flat` by examining the composite primary key `(booking_id, session_code)` alongside repeating entity attributes (`organizer_id`/`organizer_name`/`organizer_email`, `venue_code`/`venue_name`/`venue_city`/`venue_capacity`) and the comma-delimited `speaker_list` field. I resolved multi-valued atomicity first (1NF) by extracting speakers into their own entity and junction table, then eliminated partial dependencies on `booking_id` (2NF), and finally separated transitively dependent organizer and venue attributes into standalone lookup tables (3NF).

### 1. Data Anomalies in `event_booking_flat`
- **Update Anomaly:** `V-METRO` (`Metro Tech Auditorium`, `Quezon City`, capacity `300`) is duplicated across **3 rows** (`(101, 'SESS-A1')`, `(101, 'SESS-A2')`, and `(103, 'SESS-A1')`), and `Tech Forward PH` (`info@techforward.ph`) repeats across both sessions of booking `101`. If `Metro Tech Auditorium` expands its capacity from `300` to `350`, all 3 rows must be updated; missing even one row leaves conflicting capacities for the exact same venue.
- **Insertion Anomaly:** Because the primary key is `(booking_id, session_code)` with `NOT NULL` columns for `booking_date`, `event_title`, `ticket_category`, `ticket_price`, and `tickets_booked`, EventHub cannot register a new partner venue (such as `'V-CAMPUS'`, `University Amphitheater`) or a new organizer until a customer books a session there—forcing administrators either to wait or to invent fake dummy booking rows.
- **Deletion Anomaly:** Venue `'V-PARK'` (`Greenfield Innovation Center`, `Pasig`, capacity `80`) appears only in bookings `105` and `106`, and `'Innovate Campus Lab'` (`lead@innovatecampus.edu`) appears only in row `(103, 'SESS-A1')`. If booking `103` is canceled and deleted, EventHub simultaneously loses the entire master record of organizer `Innovate Campus Lab` and its email address.

### 2. Functional Dependencies
- `(booking_id, session_code) -> ticket_category, ticket_price, tickets_booked, speaker_list` *(multi-valued in flat table; resolved via junction table in 1NF)*
- `booking_id -> booking_date, event_title, organizer_id, venue_code` *(partial dependency on `booking_id`)*
- `organizer_id -> organizer_name, organizer_email` *(transitive dependency via `booking_id -> organizer_id`)*
- `venue_code -> venue_name, venue_city, venue_capacity` *(transitive dependency via `booking_id -> venue_code`)*

### 3. Normalization Progression
- **First Normal Form (1NF)** (include how speakers become atomic rows):
  Removed the comma-separated `speaker_list` column (e.g., `'Dr. Perez, Engr. Cruz'`) so every cell holds a single atomic value. Modeled `speakers` as an independent entity (`speaker_id`, `speaker_name`) and created the `session_speakers` junction table (`booking_id`, `session_code`, `speaker_id`) so each speaker assignment becomes its own atomic row.
- **Second Normal Form (2NF):**
  Identified that `booking_date`, `event_title`, `organizer_id`, `organizer_name`, `organizer_email`, `venue_code`, `venue_name`, `venue_city`, and `venue_capacity` depend only on `booking_id` rather than the full composite key `(booking_id, session_code)`. Split booking-level attributes into `events` (keyed by `booking_id`), created `sessions` (keyed by `session_code`), and kept only full-key attributes (`ticket_category`, `ticket_price`, `tickets_booked`, `booking_status`) in `booking_sessions (booking_id, session_code)`.
- **Third Normal Form (3NF):**
  Eliminated transitive dependencies inside `events` where `booking_id -> organizer_id -> organizer_name, organizer_email` and `booking_id -> venue_code -> venue_name, venue_city, venue_capacity`. Extracted `organizers` (keyed by `organizer_id`) and `venues` (keyed by `venue_code`), leaving `organizer_id` and `venue_code` in `events` as foreign keys so every non-key column in every table depends directly and solely on its primary key.

### 4. Final Relational Schema Notation
```text
organizers(<u>organizer_id</u>, organizer_name, organizer_email)
venues(<u>venue_code</u>, venue_name, venue_city, venue_capacity)
events(<u>booking_id</u>, booking_date, event_title, organizer_id [FK], venue_code [FK])
sessions(<u>session_code</u>)
booking_sessions(<u>booking_id</u> [FK], <u>session_code</u> [FK], ticket_category, ticket_price, tickets_booked, booking_status)
speakers(<u>speaker_id</u>, speaker_name)
session_speakers(<u>booking_id</u> [FK], <u>session_code</u> [FK], <u>speaker_id</u> [FK])
```

### Evidence
- **Update Anomaly Rows:** `(101, 'SESS-A1')`, `(101, 'SESS-A2')`, and `(103, 'SESS-A1')` all repeat `'V-METRO'`, `'Metro Tech Auditorium'`, `'Quezon City'`, `300`.
- **Insertion Anomaly Evidence:** Primary key `(booking_id, session_code)` cannot be `NULL`, preventing insertion of a venue without an active booking.
- **Deletion Anomaly Row:** `(103, 'SESS-A1')` is the sole row storing `organizer_id = 3` (`'Innovate Campus Lab'`, `'lead@innovatecampus.edu'`).
- **1NF Multi-Valued Rows:** `(101, 'SESS-A1')` stores `'Dr. Perez, Engr. Cruz'`, `(103, 'SESS-A1')` stores `'Dr. Perez, Ms. Lim'`, `(104, 'SESS-C1')` stores `'Prof. Santos, Dr. Reyes'`, and `(106, 'SESS-D2')` stores `'Dr. Aquino, Engr. Tan'`.

### Reflection
A single column cannot store multiple speaker names without violating 1NF atomicity, and adding numbered columns (`speaker1`, `speaker2`) creates repeating groups, arbitrary caps on speaker counts, and awkward multi-column search queries. A junction table (`session_speakers`) cleanly resolves the many-to-many relationship by giving each `(booking_id, session_code, speaker_id)` pairing its own atomic row.

---

## Task 2: DDL Implementation with Constraints

### Approach
I created the 7 normalized tables in dependency order (parent lookup tables `organizers`, `venues`, `sessions`, and `speakers` first, followed by `events`, `booking_sessions`, and `session_speakers`). I chose exact types (`INT`, `VARCHAR`, `DATE`, `DECIMAL(8,2)`), enforced `NOT NULL` on all mandatory business fields, added `UNIQUE` constraints on `organizer_email` and `speaker_name`, set `DEFAULT 'CONFIRMED'` on `booking_status`, and defined `CHECK` constraints guaranteeing `venue_capacity > 0`, `ticket_price >= 0.00`, and `tickets_booked > 0`.

### Code / Query Used
```sql
CREATE TABLE organizers (
    organizer_id INT PRIMARY KEY,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE venues (
    venue_code VARCHAR(20) PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    CONSTRAINT chk_venue_capacity CHECK (venue_capacity > 0)
);

CREATE TABLE events (
    booking_id INT PRIMARY KEY,
    booking_date DATE NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    CONSTRAINT fk_events_organizer FOREIGN KEY (organizer_id) REFERENCES organizers(organizer_id),
    CONSTRAINT fk_events_venue FOREIGN KEY (venue_code) REFERENCES venues(venue_code)
);

CREATE TABLE sessions (
    session_code VARCHAR(20) PRIMARY KEY
);

CREATE TABLE booking_sessions (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
    PRIMARY KEY (booking_id, session_code),
    CONSTRAINT fk_bs_booking FOREIGN KEY (booking_id) REFERENCES events(booking_id),
    CONSTRAINT fk_bs_session FOREIGN KEY (session_code) REFERENCES sessions(session_code),
    CONSTRAINT chk_ticket_price CHECK (ticket_price >= 0.00),
    CONSTRAINT chk_tickets_booked CHECK (tickets_booked > 0)
);

CREATE TABLE speakers (
    speaker_id INT PRIMARY KEY AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (booking_id, session_code, speaker_id),
    CONSTRAINT fk_ss_booking_session FOREIGN KEY (booking_id, session_code)
        REFERENCES booking_sessions(booking_id, session_code) ON DELETE CASCADE,
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id)
        REFERENCES speakers(speaker_id) ON DELETE RESTRICT
);
```
*(Full script saved in `task2_schema_ddl.sql`.)*

### Evidence: Table Verification (SHOW TABLES / DESCRIBE)
```sql
mysql> SHOW TABLES;
+----------------------------+
| Tables_in_eventhub_midterm |
+----------------------------+
| booking_sessions           |
| event_booking_flat         |
| events                     |
| organizers                 |
| session_speakers           |
| sessions                   |
| speakers                   |
| venues                     |
+----------------------------+
8 rows in set (0.00 sec)

mysql> DESCRIBE venues;
+----------------+--------------+------+-----+---------+-------+
| Field          | Type         | Null | Key | Default | Extra |
+----------------+--------------+------+-----+---------+-------+
| venue_code     | varchar(20)  | NO   | PRI | NULL    |       |
| venue_name     | varchar(100) | NO   |     | NULL    |       |
| venue_city     | varchar(50)  | NO   |     | NULL    |       |
| venue_capacity | int          | NO   |     | NULL    |       |
+----------------+--------------+------+-----+---------+-------+

mysql> DESCRIBE booking_sessions;
+-----------------+--------------+------+-----+-----------+-------+
| Field           | Type         | Null | Key | Default   | Extra |
+-----------------+--------------+------+-----+-----------+-------+
| booking_id      | int          | NO   | PRI | NULL      |       |
| session_code    | varchar(20)  | NO   | PRI | NULL      |       |
| ticket_category | varchar(50)  | NO   |     | NULL      |       |
| ticket_price    | decimal(8,2) | NO   |     | NULL      |       |
| tickets_booked  | int          | NO   |     | NULL      |       |
| booking_status  | varchar(20)  | NO   |     | CONFIRMED |       |
+-----------------+--------------+------+-----+-----------+-------+

mysql> DESCRIBE session_speakers;
+--------------+-------------+------+-----+---------+-------+
| Field        | Type        | Null | Key | Default | Extra |
+--------------+-------------+------+-----+---------+-------+
| booking_id   | int         | NO   | PRI | NULL    |       |
| session_code | varchar(20) | NO   | PRI | NULL    |       |
| speaker_id   | int         | NO   | PRI | NULL    |       |
+--------------+-------------+------+-----+---------+-------+
```

### Reflection
Both `booking_sessions` (`PRIMARY KEY (booking_id, session_code)`) and `session_speakers` (`PRIMARY KEY (booking_id, session_code, speaker_id)`) needed composite primary keys. In `booking_sessions`, neither `booking_id` alone (booking `101` has two sessions) nor `session_code` alone (`SESS-A1` appears in bookings `101` and `103`) uniquely identifies a line item—only their combination does; similarly, `session_speakers` requires the composite session key plus `speaker_id` to prevent assigning the same speaker twice to the same session.

---

## Task 3: Data Migration & Safe DML Operations

### Approach
I migrated distinct records from `event_booking_flat` into `organizers` (4 rows), `venues` (3 rows), `events` (6 rows), `sessions` (6 rows), and `booking_sessions` (7 rows) using `INSERT INTO ... SELECT DISTINCT`, then inserted the 7 distinct atomic speaker names into `speakers` and mapped all 11 session-speaker assignments into `session_speakers`. Next, I inserted `'V-CAMPUS'`, executed the 4-step Safe Change Loop for the 10% ticket price increase and the `'V-TEMP'` deletion, and tested constraint enforcement with `-100.00`.

### Code / Query Used
```sql
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email FROM event_booking_flat;

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity FROM event_booking_flat;

INSERT INTO events (booking_id, booking_date, event_title, organizer_id, venue_code)
SELECT DISTINCT booking_id, booking_date, event_title, organizer_id, venue_code FROM event_booking_flat;

INSERT INTO sessions (session_code)
SELECT DISTINCT session_code FROM event_booking_flat;

INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
SELECT booking_id, session_code, ticket_category, ticket_price, tickets_booked FROM event_booking_flat;

INSERT INTO speakers (speaker_name) VALUES
('Dr. Perez'), ('Engr. Cruz'), ('Prof. Santos'), ('Ms. Lim'), ('Dr. Reyes'), ('Dr. Aquino'), ('Engr. Tan');

-- (Full session_speakers junction inserts and DML operations are in task3_dml_operations.sql)

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-CAMPUS', 'University Amphitheater', 'Quezon City', 500);
```
*(Full script saved in `task3_dml_operations.sql`.)*

### Safe Change Loop: 10% Ticket Price Increase
- **Step 1 (Preview Rows):**
  ```sql
  SELECT booking_id, session_code, ticket_category, ticket_price,
         ROUND(ticket_price * 1.10, 2) AS projected_price
  FROM booking_sessions
  WHERE ticket_price > 400.00
  ORDER BY booking_id, session_code;
  ```
- **Step 2 (Confirm Target Count):**
  Confirmed exactly **4 rows** match `ticket_price > 400.00`: `(101, 'SESS-A1')` at `500.00`, `(101, 'SESS-A2')` at `1200.00`, `(105, 'SESS-D1')` at `1500.00`, and `(106, 'SESS-D2')` at `600.00` (while rows at `350.00` and `250.00` are untouched).
- **Step 3 (Execute UPDATE):**
  ```sql
  UPDATE booking_sessions
  SET ticket_price = ROUND(ticket_price * 1.10, 2)
  WHERE ticket_price > 400.00;
  ```
- **Step 4 (Verify Changes):**
  ```sql
  SELECT booking_id, session_code, ticket_category, ticket_price
  FROM booking_sessions
  ORDER BY booking_id, session_code;
  -- Verified new prices: (101, SESS-A1)=550.00, (101, SESS-A2)=1320.00, (105, SESS-D1)=1650.00, (106, SESS-D2)=660.00
  ```

### Safe Change Loop: DELETE of `V-TEMP`
- **Step 1 (Preview Rows):**
  ```sql
  SELECT venue_code, venue_name, venue_city, venue_capacity
  FROM venues
  WHERE venue_code = 'V-TEMP';
  ```
- **Step 2 (Confirm Target Count):**
  Confirmed **1 row** matches `venue_code = 'V-TEMP'` (`Temporary Pop-Up Pavilion`, `Makati`, capacity `60`).
- **Step 3 (Execute DELETE):**
  ```sql
  DELETE FROM venues
  WHERE venue_code = 'V-TEMP';
  ```
- **Step 4 (Verify Changes):**
  ```sql
  SELECT venue_code, venue_name, venue_city, venue_capacity
  FROM venues
  ORDER BY venue_code;
  -- Verified 4 active partner venues remain: V-BAY, V-CAMPUS, V-METRO, V-PARK
  ```

### Evidence: Constraint Protection Verification
- **Invalid SQL Statement:**
  ```sql
  INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
  VALUES (102, 'SESS-A2', 'Promo', -100.00, 1);
  ```
- **MySQL Error Message Received:**
  ```text
  ERROR 3819 (HY000): Check constraint 'chk_ticket_price' is violated.
  ```

### Reflection
Targeting `DELETE` by primary key (`WHERE venue_code = 'V-TEMP'`) guarantees that at most one exact row can match because `venue_code` is unique and immutable, whereas filtering by `venue_name` risks wiping out multiple rows if two venues share a similar name or if a wildcard/partial match is used accidentally.

---

## Task 4: Filtering, Functions & Aggregate Analytics

### Approach
I wrote the four analytical queries against the migrated 3NF tables (reflecting the updated ticket prices from Task 3), using explicit parentheses in Query 1 so `AND` binds the date window around the `OR` condition, scalar `CONCAT` and `DATEDIFF` functions in Query 2, `LIKE` wildcards in Query 3, and `GROUP BY` with `HAVING` in Query 4.

### Query 1: Compound Logical Filtering with Precedence
**SQL Query:**
```sql
SELECT bs.booking_id,
       bs.session_code,
       e.booking_date,
       bs.ticket_category,
       bs.ticket_price,
       bs.tickets_booked
FROM booking_sessions bs
INNER JOIN events e ON bs.booking_id = e.booking_id
WHERE (e.booking_date BETWEEN '2025-04-10' AND '2025-04-20')
  AND (bs.ticket_category = 'VIP' OR bs.ticket_price > 500.00)
ORDER BY e.booking_date, bs.booking_id, bs.session_code;
```
**Output:**
```text
+------------+--------------+--------------+-----------------+--------------+----------------+
| booking_id | session_code | booking_date | ticket_category | ticket_price | tickets_booked |
+------------+--------------+--------------+-----------------+--------------+----------------+
|        101 | SESS-A1      | 2025-04-10   | Standard        |       550.00 |              4 |
|        101 | SESS-A2      | 2025-04-10   | VIP             |      1320.00 |              2 |
|        105 | SESS-D1      | 2025-04-20   | VIP             |      1650.00 |              1 |
+------------+--------------+--------------+-----------------+--------------+----------------+
3 rows in set (0.00 sec)
```

### Query 2: Scalar String & Date Functions
**SQL Query:**
```sql
SELECT e.booking_id,
       e.event_title,
       CONCAT(o.organizer_name, '<', o.organizer_email, '>') AS contact_card,
       e.booking_date,
       DATEDIFF('2025-05-01', e.booking_date) AS days_elapsed_to_may1
FROM events e
INNER JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY e.booking_id;
```
**Output:**
```text
+------------+-----------------------------+----------------------------------------------------+--------------+----------------------+
| booking_id | event_title                 | contact_card                                       | booking_date | days_elapsed_to_may1 |
+------------+-----------------------------+----------------------------------------------------+--------------+----------------------+
|        101 | Modern Web & DB Summit      | Tech Forward PH<info@techforward.ph>               | 2025-04-10   |                   21 |
|        102 | Urban Ecology Seminar       | Green Earth Initiative<contact@greenearth.org>     | 2025-04-12   |                   19 |
|        103 | AI & Cloud Infrastructure   | Innovate Campus Lab<lead@innovatecampus.edu>       | 2025-04-15   |                   16 |
|        104 | Community Climate Action    | Green Earth Initiative<contact@greenearth.org>     | 2025-04-18   |                   13 |
|        105 | Health Informatics 2025     | Digital Health Alliance<care@digitalhealth.ph>     | 2025-04-20   |                   11 |
|        106 | Telemedicine Implementation | Digital Health Alliance<care@digitalhealth.ph>     | 2025-04-22   |                    9 |
+------------+-----------------------------+----------------------------------------------------+--------------+----------------------+
6 rows in set (0.00 sec)
```

### Query 3: Pattern Matching with LIKE Wildcards
**SQL Query:**
```sql
SELECT venue_code,
       venue_name,
       venue_city,
       venue_capacity
FROM venues
WHERE venue_city LIKE '%City'
   OR venue_city LIKE 'M%'
ORDER BY venue_code;
```
**Output:**
```text
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-BAY      | Bayview Convention Hall | Manila      |            150 |
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
| V-METRO    | Metro Tech Auditorium   | Quezon City |            300 |
+------------+-------------------------+-------------+----------------+
3 rows in set (0.00 sec)
```

### Query 4: GROUP BY and HAVING Summary
**SQL Query:**
```sql
SELECT ticket_category,
       SUM(tickets_booked) AS total_tickets_booked,
       SUM(tickets_booked * ticket_price) AS gross_revenue
FROM booking_sessions
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY gross_revenue DESC;
```
**Output:**
```text
+-----------------+----------------------+---------------+
| ticket_category | total_tickets_booked | gross_revenue |
+-----------------+----------------------+---------------+
| Standard        |                   18 |       8960.00 |
| Student         |                   10 |       2500.00 |
+-----------------+----------------------+---------------+
2 rows in set (0.00 sec)
```
*(Note: `VIP` has only `2 + 1 = 3` total tickets booked, so `HAVING SUM(tickets_booked) >= 5` excludes it.)*

### Reflection
`WHERE` filters individual rows *before* grouping occurs and cannot evaluate aggregate functions like `SUM(tickets_booked)`, whereas `HAVING` executes *after* `GROUP BY` aggregates rows into category buckets so it can filter out groups whose summed ticket count is below `5`.

---

## Task 5: Multi-Table Joins & Outer Join Diagnostics

### Approach
I joined the four core normalized tables (`booking_sessions`, `events`, `venues`, and `organizers`) along their primary-to-foreign key paths (`booking_id`, `venue_code`, and `organizer_id`) to reconstruct the unified booking report, then used `LEFT JOIN` starting from `venues` to diagnose unbooked venues and demonstrate the `ON` vs. `WHERE` outer-join filter behavior.

### 1. Multi-Table INNER JOIN
**SQL Query:**
```sql
SELECT e.booking_id,
       bs.session_code,
       e.event_title AS `Event Title`,
       o.organizer_name AS `Organizer Name`,
       v.venue_name AS `Venue Name`,
       bs.ticket_category AS `Ticket Category`,
       bs.tickets_booked AS `Tickets Booked`,
       (bs.tickets_booked * bs.ticket_price) AS `Total Price`
FROM booking_sessions bs
INNER JOIN events e ON bs.booking_id = e.booking_id
INNER JOIN venues v ON e.venue_code = v.venue_code
INNER JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY e.booking_id, bs.session_code;
```
**Output:**
```text
+------------+--------------+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
| booking_id | session_code | Event Title                 | Organizer Name          | Venue Name                   | Ticket Category | Tickets Booked | Total Price |
+------------+--------------+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
|        101 | SESS-A1      | Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | Standard        |              4 |     2200.00 |
|        101 | SESS-A2      | Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | VIP             |              2 |     2640.00 |
|        102 | SESS-B1      | Urban Ecology Seminar       | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              5 |     1750.00 |
|        103 | SESS-A1      | AI & Cloud Infrastructure   | Innovate Campus Lab     | Metro Tech Auditorium        | Student         |             10 |     2500.00 |
|        104 | SESS-C1      | Community Climate Action    | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              3 |     1050.00 |
|        105 | SESS-D1      | Health Informatics 2025     | Digital Health Alliance | Greenfield Innovation Center | VIP             |              1 |     1650.00 |
|        106 | SESS-D2      | Telemedicine Implementation | Digital Health Alliance | Greenfield Innovation Center | Standard        |              6 |     3960.00 |
+------------+--------------+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
7 rows in set (0.00 sec)
```

### 2. Finding Unbooked Venues (LEFT JOIN ... IS NULL)
**SQL Query:**
```sql
SELECT v.venue_code,
       v.venue_name,
       v.venue_city,
       v.venue_capacity
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
WHERE e.booking_id IS NULL
ORDER BY v.venue_code;
```
**Output:**
```text
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
+------------+-------------------------+-------------+----------------+
1 row in set (0.00 sec)
```

### 3. The "Silent Inner Join" Trap Comparison
- **Version A (Flawed WHERE filter):**
  ```sql
  SELECT v.venue_code, v.venue_name, e.booking_id, bs.session_code, bs.ticket_category, bs.ticket_price
  FROM venues v
  LEFT JOIN events e ON v.venue_code = e.venue_code
  LEFT JOIN booking_sessions bs ON e.booking_id = bs.booking_id
  WHERE bs.ticket_category = 'VIP'
  ORDER BY v.venue_code;
  ```
  *Result / Behavior:* Returns only **2 rows** (`V-METRO` and `V-PARK`). Both `V-CAMPUS` (unbooked) and `V-BAY` (booked only for Standard tickets) vanish completely.
- **Version B (Correct ON condition):**
  ```sql
  SELECT v.venue_code, v.venue_name, e.booking_id, bs.session_code, bs.ticket_category, bs.ticket_price
  FROM venues v
  LEFT JOIN events e ON v.venue_code = e.venue_code
  LEFT JOIN booking_sessions bs
         ON e.booking_id = bs.booking_id
        AND bs.ticket_category = 'VIP'
  ORDER BY v.venue_code, e.booking_id;
  ```
  *Result / Behavior:* Preserves all **4 venues** (`V-BAY`, `V-CAMPUS`, `V-METRO`, `V-PARK`), showing VIP session details where they exist (`V-METRO`, `V-PARK`) and `NULL` session columns for venues with no VIP bookings (`V-BAY`, `V-CAMPUS`).
- **Technical Explanation:**
  In SQL execution order, `LEFT JOIN` runs first and pads unmatched left-side venues with `NULL` values in right-side columns (`bs.ticket_category` becomes `NULL`), and `WHERE` runs afterward to filter the combined rows. Because `NULL = 'VIP'` evaluates to `UNKNOWN` (not `TRUE`), the `WHERE` clause discards every `NULL`-padded row and silently converts the `LEFT JOIN` into an `INNER JOIN`; placing `AND bs.ticket_category = 'VIP'` in the `ON` clause filters right-side rows *before* the outer join preserves all left-side venues.

### Reflection
In SQL three-valued logic, `NULL` represents an unknown/missing value rather than an ordinary value, so `e.booking_id = NULL` always evaluates to `UNKNOWN` and returns zero rows; `WHERE e.booking_id IS NULL` is the proper predicate to detect unmatched outer-join rows.

---

## Task 6: Schema Evolution & Cross-Week Synthesis

### Approach
I evolved `venues` via `ALTER TABLE` to add `venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'` along with a `CHECK` constraint restricting values to `'ACTIVE'`, `'RENOVATION'`, or `'INACTIVE'`. I then updated `'V-PARK'` to `'RENOVATION'` via its primary key, confirmed that `'CLOSED'` is rejected by the constraint, and executed the integrated synthesis report combining joins, `WHERE` status filtering, `GROUP BY`, `HAVING`, and `ORDER BY`.

### 1. ALTER TABLE Statement & Status Constraint
```sql
ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'));
```

### 2. Targeted Primary-Key UPDATE
```sql
UPDATE venues
SET venue_status = 'RENOVATION'
WHERE venue_code = 'V-PARK';
```

### 3. Constraint Test (invalid status)
- **Invalid SQL Statement:**
  ```sql
  UPDATE venues
  SET venue_status = 'CLOSED'
  WHERE venue_code = 'V-METRO';
  ```
- **MySQL Error Message Received:**
  ```text
  ERROR 3819 (HY000): Check constraint 'chk_venue_status' is violated.
  ```

### 4. Integrated Synthesis Report Query
**SQL Query:**
```sql
SELECT v.venue_name,
       v.venue_city,
       COUNT(bs.session_code) AS total_bookings_count,
       SUM(bs.tickets_booked) AS total_attendees,
       ROUND(AVG(bs.ticket_price), 2) AS avg_ticket_price,
       SUM(bs.tickets_booked * bs.ticket_price) AS total_revenue
FROM venues v
INNER JOIN events e ON v.venue_code = e.venue_code
INNER JOIN booking_sessions bs ON e.booking_id = bs.booking_id
WHERE v.venue_status = 'ACTIVE'
GROUP BY v.venue_name, v.venue_city
HAVING AVG(bs.ticket_price) > 300.00
ORDER BY total_revenue DESC;
```
**Output:**
```text
+-------------------------+-------------+----------------------+-----------------+------------------+---------------+
| venue_name              | venue_city  | total_bookings_count | total_attendees | avg_ticket_price | total_revenue |
+-------------------------+-------------+----------------------+-----------------+------------------+---------------+
| Metro Tech Auditorium   | Quezon City |                    3 |              16 |           706.67 |       7340.00 |
| Bayview Convention Hall | Manila      |                    2 |               8 |           350.00 |       2800.00 |
+-------------------------+-------------+----------------------+-----------------+------------------+---------------+
2 rows in set (0.00 sec)
```
*(Note: `Greenfield Innovation Center` (`V-PARK`) is excluded by `WHERE v.venue_status = 'ACTIVE'` because it is in `'RENOVATION'`, and `University Amphitheater` (`V-CAMPUS`) has no inner-joined bookings.)*

### Reflection
When adding a `NOT NULL` column to a table that already contains rows, MySQL needs a concrete value to populate into the new column for every existing record; supplying `DEFAULT 'ACTIVE'` automatically backfills `'ACTIVE'` across all existing venues so the `NOT NULL` constraint is immediately satisfied without failing.

---

## Task 7: Self-Review & Reflection

### Self-Audit Checklist
- [x] All three anomalies (update, insert, delete) clearly explained with examples
- [x] Schema systematically normalized from flat table $ightarrow$ 1NF $ightarrow$ 2NF $ightarrow$ 3NF
- [x] Speakers modeled with a junction table
- [x] All primary keys underlined and foreign keys marked in schema notation
- [x] DDL created with `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints
- [x] 4-step Safe Change Loop followed for the `UPDATE` and the `DELETE`
- [x] Invalid insert correctly triggered and documented MySQL constraint error
- [x] Query 1 properly uses parentheses for `AND` / `OR` operator precedence
- [x] Query 4 properly uses `HAVING` instead of `WHERE` for aggregate filter
- [x] Outer join missing-record query uses `IS NULL` check
- [x] Silent inner join trap clearly explained with both query variations
- [x] `ALTER TABLE` successfully executed and invalid status rejected
- [x] Integrated synthesis report combines joins, aggregation, grouping, and ordering

### Concluding Reflection
1. **What was the most significant challenge when decomposing the unnormalized flat table into 3NF, and how did separating entities improve data integrity?**  
   The most significant challenge was untangling the multi-valued `speaker_list` alongside the overlapping partial dependencies on `booking_id` and transitive dependencies on `venue_code` and `organizer_id` without losing which speakers presented in which session. Modeling `speakers` and `session_speakers` as a junction table while isolating `venues` and `organizers` eliminated duplicate storage—so registering `'V-CAMPUS'` before any booking existed (Task 3) and updating `'V-PARK'` to `'RENOVATION'` in a single row (Task 6) worked cleanly with zero update, insertion, or deletion anomalies.

2. **What are the practical performance tradeoffs between keeping a single flat table versus querying multiple normalized tables using `JOIN`s in a high-traffic production environment?**  
   A single flat table avoids multi-table `JOIN` overhead on read-heavy dashboards, whereas a 3NF schema requires joining four or more tables (as in Task 5 and Task 6) to assemble unified reports. However, in a high-traffic transactional environment, 3NF dramatically improves write throughput, reduces storage footprint, prevents lock contention across duplicated rows during updates (such as the Task 3 price adjustment or Task 6 venue status update), and guarantees single-source-of-truth integrity via foreign keys and `CHECK` constraints, while indexed foreign keys keep production `JOIN` queries fast.
