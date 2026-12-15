-- ============================================================================
-- INFOMAN1 Prelim Lab Exam - Task 3: MySQL DDL Implementation
-- Database: toolshare_prelim
-- ============================================================================

CREATE DATABASE IF NOT EXISTS toolshare_prelim;
USE toolshare_prelim;

-- 1. Storage Location (Parent table for Tool)
CREATE TABLE IF NOT EXISTS storage_location (
    location_code VARCHAR(10) PRIMARY KEY,
    description   VARCHAR(100) NOT NULL
);

-- 2. Member
CREATE TABLE IF NOT EXISTS member (
    member_id   INT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    phone       VARCHAR(20),
    join_date   DATE NOT NULL
);

-- 3. Tool (Total participation in storage_location enforced via NOT NULL FK)
CREATE TABLE IF NOT EXISTS tool (
    tool_id       INT PRIMARY KEY,
    tool_name     VARCHAR(100) NOT NULL,
    category      VARCHAR(50) NOT NULL,
    purchase_date DATE NOT NULL,
    location_code VARCHAR(10) NOT NULL,
    CONSTRAINT fk_tool_location
        FOREIGN KEY (location_code) REFERENCES storage_location (location_code)
);

-- 4. Certification
CREATE TABLE IF NOT EXISTS certification (
    cert_id   INT PRIMARY KEY,
    cert_name VARCHAR(100) NOT NULL
);

-- 5. Tool Requirement (Junction table resolving M:N between tool and certification)
CREATE TABLE IF NOT EXISTS tool_requirement (
    tool_id INT NOT NULL,
    cert_id INT NOT NULL,
    PRIMARY KEY (tool_id, cert_id),
    CONSTRAINT fk_req_tool
        FOREIGN KEY (tool_id) REFERENCES tool (tool_id),
    CONSTRAINT fk_req_cert
        FOREIGN KEY (cert_id) REFERENCES certification (cert_id)
);

-- 6. Member Certification (Junction table resolving M:N between member and certification)
CREATE TABLE IF NOT EXISTS member_certification (
    member_id       INT NOT NULL,
    cert_id         INT NOT NULL,
    completion_date DATE NOT NULL,
    PRIMARY KEY (member_id, cert_id),
    CONSTRAINT fk_mc_member
        FOREIGN KEY (member_id) REFERENCES member (member_id),
    CONSTRAINT fk_mc_cert
        FOREIGN KEY (cert_id) REFERENCES certification (cert_id)
);

-- 7. Borrowing (Junction table resolving M:N between member and tool)
CREATE TABLE IF NOT EXISTS borrowing (
    borrow_id   INT PRIMARY KEY,
    member_id   INT NOT NULL,
    tool_id     INT NOT NULL,
    borrow_date DATE NOT NULL,
    return_date DATE NULL,
    CONSTRAINT fk_borrow_member
        FOREIGN KEY (member_id) REFERENCES member (member_id),
    CONSTRAINT fk_borrow_tool
        FOREIGN KEY (tool_id) REFERENCES tool (tool_id)
);

-- Verify all table structures
SHOW TABLES;
DESCRIBE storage_location;
DESCRIBE member;
DESCRIBE tool;
DESCRIBE certification;
DESCRIBE tool_requirement;
DESCRIBE member_certification;
DESCRIBE borrowing;
