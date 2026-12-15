-- =====================================================================
-- INFOMAN1 Midterm Practical Assessment - Task 6: Schema Evolution & Synthesis
-- Database: eventhub_midterm
-- =====================================================================

USE eventhub_midterm;

-- 1. Schema Evolution: Add venue_status with DEFAULT 'ACTIVE' and CHECK constraint
ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'));

-- 2. Safe Primary-Key UPDATE: Set V-PARK to 'RENOVATION'
SELECT venue_code, venue_name, venue_status
FROM venues
WHERE venue_code = 'V-PARK';

UPDATE venues
SET venue_status = 'RENOVATION'
WHERE venue_code = 'V-PARK';

SELECT venue_code, venue_name, venue_status
FROM venues
ORDER BY venue_code;

-- 3. Constraint Test: Attempt invalid status 'CLOSED'
-- Expected MySQL Error: ERROR 3819 (HY000): Check constraint 'chk_venue_status' is violated.
UPDATE venues
SET venue_status = 'CLOSED'
WHERE venue_code = 'V-METRO';

-- 4. Integrated Analytical Report Query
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
