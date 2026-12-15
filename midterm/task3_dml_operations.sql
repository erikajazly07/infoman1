-- =====================================================================
-- INFOMAN1 Midterm Practical Assessment - Task 3: Data Migration & Safe DML
-- Database: eventhub_midterm
-- =====================================================================

USE eventhub_midterm;

-- 1. Migrate distinct entities from event_booking_flat into 3NF tables
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email
FROM event_booking_flat
ORDER BY organizer_id;

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity
FROM event_booking_flat
ORDER BY venue_code;

INSERT INTO events (booking_id, booking_date, event_title, organizer_id, venue_code)
SELECT DISTINCT booking_id, booking_date, event_title, organizer_id, venue_code
FROM event_booking_flat
ORDER BY booking_id;

INSERT INTO sessions (session_code)
SELECT DISTINCT session_code
FROM event_booking_flat
ORDER BY session_code;

INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
SELECT booking_id, session_code, ticket_category, ticket_price, tickets_booked
FROM event_booking_flat
ORDER BY booking_id, session_code;

-- Insert distinct atomic speaker names
INSERT INTO speakers (speaker_name) VALUES
('Dr. Perez'),
('Engr. Cruz'),
('Prof. Santos'),
('Ms. Lim'),
('Dr. Reyes'),
('Dr. Aquino'),
('Engr. Tan');

-- Populate session_speakers junction table atomically
INSERT INTO session_speakers (booking_id, session_code, speaker_id)
SELECT 101, 'SESS-A1', speaker_id FROM speakers WHERE speaker_name IN ('Dr. Perez', 'Engr. Cruz')
UNION ALL
SELECT 101, 'SESS-A2', speaker_id FROM speakers WHERE speaker_name IN ('Engr. Cruz')
UNION ALL
SELECT 102, 'SESS-B1', speaker_id FROM speakers WHERE speaker_name IN ('Prof. Santos')
UNION ALL
SELECT 103, 'SESS-A1', speaker_id FROM speakers WHERE speaker_name IN ('Dr. Perez', 'Ms. Lim')
UNION ALL
SELECT 104, 'SESS-C1', speaker_id FROM speakers WHERE speaker_name IN ('Prof. Santos', 'Dr. Reyes')
UNION ALL
SELECT 105, 'SESS-D1', speaker_id FROM speakers WHERE speaker_name IN ('Dr. Aquino')
UNION ALL
SELECT 106, 'SESS-D2', speaker_id FROM speakers WHERE speaker_name IN ('Dr. Aquino', 'Engr. Tan');

-- 2. Add new venue 'V-CAMPUS'
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-CAMPUS', 'University Amphitheater', 'Quezon City', 500);

-- 3. Safe Change Loop: 10% ticket price increase on tickets priced above 400.00
-- Step 1 & 2: Preview target rows and confirm count (4 rows expected)
SELECT booking_id, session_code, ticket_category, ticket_price,
       ROUND(ticket_price * 1.10, 2) AS projected_price
FROM booking_sessions
WHERE ticket_price > 400.00
ORDER BY booking_id, session_code;

-- Step 3: Execute targeted UPDATE
UPDATE booking_sessions
SET ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE ticket_price > 400.00;

-- Step 4: Verify changes
SELECT booking_id, session_code, ticket_category, ticket_price
FROM booking_sessions
ORDER BY booking_id, session_code;

-- 4. Safe Change Loop: Insert and DELETE temporary venue 'V-TEMP'
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-TEMP', 'Temporary Pop-Up Pavilion', 'Makati', 60);

-- Step 1 & 2: Preview target row and confirm count (1 row expected)
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 3: Execute targeted DELETE by primary key
DELETE FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 4: Verify deletion
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
ORDER BY venue_code;

-- 5. Constraint Protection Test: Attempt invalid negative ticket price (-100.00)
-- Expected MySQL Error: ERROR 3819 (HY000): Check constraint 'chk_ticket_price' is violated.
INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
VALUES (102, 'SESS-A2', 'Promo', -100.00, 1);
