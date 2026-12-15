-- =====================================================================
-- INFOMAN1 Midterm Practical Assessment - Task 4: Filtering & Analytics
-- Database: eventhub_midterm
-- =====================================================================

USE eventhub_midterm;

-- Query 1: Compound Logical Filtering with Explicit Precedence
-- Bookings between '2025-04-10' and '2025-04-20' AND (VIP OR price > 500.00)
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

-- Query 2: Scalar String & Date Functions
SELECT e.booking_id,
       e.event_title,
       CONCAT(o.organizer_name, '<', o.organizer_email, '>') AS contact_card,
       e.booking_date,
       DATEDIFF('2025-05-01', e.booking_date) AS days_elapsed_to_may1
FROM events e
INNER JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY e.booking_id;

-- Query 3: Pattern Matching with LIKE Wildcards
SELECT venue_code,
       venue_name,
       venue_city,
       venue_capacity
FROM venues
WHERE venue_city LIKE '%City'
   OR venue_city LIKE 'M%'
ORDER BY venue_code;

-- Query 4: GROUP BY and HAVING Summary
SELECT ticket_category,
       SUM(tickets_booked) AS total_tickets_booked,
       SUM(tickets_booked * ticket_price) AS gross_revenue
FROM booking_sessions
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY gross_revenue DESC;
