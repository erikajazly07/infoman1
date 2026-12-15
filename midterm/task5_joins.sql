-- =====================================================================
-- INFOMAN1 Midterm Practical Assessment - Task 5: Multi-Table Joins
-- Database: eventhub_midterm
-- =====================================================================

USE eventhub_midterm;

-- 1. Lossless Multi-Table INNER JOIN reconstructing the event booking report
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

-- 2. Outer Join Missing-Record Diagnostic: Unbooked Venues (LEFT JOIN ... IS NULL)
SELECT v.venue_code,
       v.venue_name,
       v.venue_city,
       v.venue_capacity
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
WHERE e.booking_id IS NULL
ORDER BY v.venue_code;

-- 3. The "Silent Inner Join" Trap Comparison
-- Version A (Flawed WHERE filter - silently drops unbooked venues like V-CAMPUS and non-VIP venues like V-BAY)
SELECT v.venue_code,
       v.venue_name,
       e.booking_id,
       bs.session_code,
       bs.ticket_category,
       bs.ticket_price
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
LEFT JOIN booking_sessions bs ON e.booking_id = bs.booking_id
WHERE bs.ticket_category = 'VIP'
ORDER BY v.venue_code;

-- Version B (Correct ON condition - preserves all venues including V-CAMPUS and V-BAY with NULLs)
SELECT v.venue_code,
       v.venue_name,
       e.booking_id,
       bs.session_code,
       bs.ticket_category,
       bs.ticket_price
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
LEFT JOIN booking_sessions bs
       ON e.booking_id = bs.booking_id
      AND bs.ticket_category = 'VIP'
ORDER BY v.venue_code, e.booking_id;
