-- =====================================================================
-- INFOMAN1 Midterm Practical Assessment - Task 2: 3NF Schema DDL
-- Database: eventhub_midterm
-- =====================================================================

USE eventhub_midterm;

DROP TABLE IF EXISTS session_speakers;
DROP TABLE IF EXISTS speakers;
DROP TABLE IF EXISTS booking_sessions;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS venues;
DROP TABLE IF EXISTS organizers;

-- 1. Organizers entity (eliminates transitive dependency from booking_id)
CREATE TABLE organizers (
    organizer_id INT PRIMARY KEY,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Venues entity (eliminates transitive dependency from booking_id)
CREATE TABLE venues (
    venue_code VARCHAR(20) PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    CONSTRAINT chk_venue_capacity CHECK (venue_capacity > 0)
);

-- 3. Events / Bookings header entity (eliminates partial dependency on booking_id)
CREATE TABLE events (
    booking_id INT PRIMARY KEY,
    booking_date DATE NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    CONSTRAINT fk_events_organizer FOREIGN KEY (organizer_id) REFERENCES organizers(organizer_id),
    CONSTRAINT fk_events_venue FOREIGN KEY (venue_code) REFERENCES venues(venue_code)
);

-- 4. Sessions lookup entity
CREATE TABLE sessions (
    session_code VARCHAR(20) PRIMARY KEY
);

-- 5. Booking-Session line items (depends on full composite PK booking_id + session_code)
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

-- 6. Speakers entity (atomizes multi-valued speaker_list)
CREATE TABLE speakers (
    speaker_id INT PRIMARY KEY AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL UNIQUE
);

-- 7. Junction table resolving M:N relationship between booking sessions and speakers
CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (booking_id, session_code, speaker_id),
    CONSTRAINT fk_ss_booking_session FOREIGN KEY (booking_id, session_code)
        REFERENCES booking_sessions(booking_id, session_code)
        ON DELETE CASCADE,
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id)
        REFERENCES speakers(speaker_id)
        ON DELETE RESTRICT
);

-- Verification queries
SHOW TABLES;
DESCRIBE organizers;
DESCRIBE venues;
DESCRIBE events;
DESCRIBE sessions;
DESCRIBE booking_sessions;
DESCRIBE speakers;
DESCRIBE session_speakers;
