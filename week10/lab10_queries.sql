-- ============================================================================
-- INFOMAN1 - Lab 10: Safe DML & Data Integrity Practical Test
-- Database: infoman1_bookstore
-- ============================================================================

CREATE DATABASE IF NOT EXISTS infoman1_bookstore;
USE infoman1_bookstore;

DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS colors;
DROP TABLE IF EXISTS sizes;

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    sku VARCHAR(30),
    price DECIMAL(10,2),
    stock_quantity INT,
    status VARCHAR(20)
);

CREATE TABLE sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    sale_date DATE,
    quantity INT,
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    manager_id INT
);

CREATE TABLE colors (
    color_name VARCHAR(30) PRIMARY KEY
);

CREATE TABLE sizes (
    size_name VARCHAR(10) PRIMARY KEY
);

INSERT INTO products (product_name, sku, price, stock_quantity, status) VALUES
('Notebook', 'NB-001', 45.00, 100, 'Active'),
('Ballpen', 'BP-001', 15.00, 250, 'Active'),
('USB Drive', 'USB-001', 350.00, 30, 'Active'),
('Ruler', 'RL-001', 25.00, 80, 'Active'),
('Eraser', 'ER-001', 10.00, 200, 'Active');

INSERT INTO sales (product_id, sale_date, quantity) VALUES
(1, '2026-08-10', 5),
(2, '2026-08-11', 10);

INSERT INTO employees VALUES
(1, 'Lea Ramos', NULL),
(2, 'Carlo Reyes', 1),
(3, 'Dana Cruz', 1);

INSERT INTO colors VALUES ('Red'), ('Blue'), ('Green');
INSERT INTO sizes VALUES ('S'), ('M'), ('L');

-- ----------------------------------------------------------------------------
-- Task 1: Safe INSERT
-- Explicit column lists + SELECT verification after each insert
-- ----------------------------------------------------------------------------
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Scientific Calculator', 'CALC-SCI-001', 850.00, 20, 'Active');

SELECT product_id, product_name, sku, price, stock_quantity, status
FROM products
WHERE product_id = 6;

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Compass', 'CMP-001', 120.00, 50, 'Active');

SELECT product_id, product_name, sku, price, stock_quantity, status
FROM products
ORDER BY product_id;

-- Rejected INSERT example (invalid DECIMAL type for price; MySQL rejects with Error 1366):
-- INSERT INTO products (product_name, sku, price, stock_quantity, status)
-- VALUES ('Protractor', 'PRT-001', 'FREE', 15, 'Active');

-- ----------------------------------------------------------------------------
-- Task 2: UPDATE & DELETE Without Collateral Damage
-- Preview -> Execute -> Verify triplets on stable primary key identifiers
-- ----------------------------------------------------------------------------
-- 2A. Update Scientific Calculator price from 850.00 to 875.00 (product_id = 6)
SELECT product_id, product_name, sku, price
FROM products
WHERE product_id = 6;

UPDATE products
SET price = 875.00
WHERE product_id = 6;

SELECT product_id, product_name, sku, price
FROM products
WHERE product_id = 6;

-- 2B. Remove Eraser test row (product_id = 5, which has zero sales)
SELECT product_id, product_name, sku, price, stock_quantity
FROM products
WHERE product_id = 5;

DELETE FROM products
WHERE product_id = 5;

SELECT product_id, product_name, sku, price, stock_quantity, status
FROM products
ORDER BY product_id;

-- ----------------------------------------------------------------------------
-- Task 3: Self Join & Cross Join
-- ----------------------------------------------------------------------------
-- 3A. Self join of employees AS e LEFT JOIN employees AS m
SELECT e.employee_id,
       e.employee_name AS employee,
       m.employee_name AS manager
FROM employees AS e
LEFT JOIN employees AS m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- 3B. CROSS JOIN of colors and sizes (3 x 3 = 9 variants)
SELECT c.color_name,
       s.size_name
FROM colors c
CROSS JOIN sizes s
ORDER BY c.color_name, s.size_name;

-- ----------------------------------------------------------------------------
-- Task 4: Constraints & Table Evolution
-- ----------------------------------------------------------------------------
-- 4A. Evolve schema by adding contact_number VARCHAR(20) to products
ALTER TABLE products
ADD COLUMN contact_number VARCHAR(20);

-- 4B-1. Enforce product_name NOT NULL
ALTER TABLE products
MODIFY COLUMN product_name VARCHAR(100) NOT NULL;

-- Passing write (valid non-null product_name):
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Highlighter', 'HL-001', 35.00, 60, 'Active');

-- Rejected write (violates NOT NULL -> Error 1048: Column 'product_name' cannot be null):
-- INSERT INTO products (product_name, sku, price, stock_quantity, status)
-- VALUES (NULL, 'NULL-NAME-01', 35.00, 60, 'Active');

-- 4B-2. Enforce sku UNIQUE
ALTER TABLE products
ADD CONSTRAINT uq_products_sku UNIQUE (sku);

-- Passing write (distinct SKU):
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Correction Tape', 'CT-001', 40.00, 90, 'Active');

-- Rejected write (duplicate SKU 'NB-001' -> Error 1062: Duplicate entry 'NB-001' for key 'products.uq_products_sku'):
-- INSERT INTO products (product_name, sku, price, stock_quantity, status)
-- VALUES ('Duplicate Notebook', 'NB-001', 50.00, 10, 'Active');

-- 4B-3. Enforce CHECK (price > 0)
ALTER TABLE products
ADD CONSTRAINT chk_products_price_positive CHECK (price > 0);

-- Passing write (positive price 25.00 > 0):
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Folder', 'FLD-001', 25.00, 120, 'Active');

-- Rejected write (non-positive price 0.00 -> Error 3819: Check constraint 'chk_products_price_positive' is violated):
-- INSERT INTO products (product_name, sku, price, stock_quantity, status)
-- VALUES ('Free Sample', 'FREE-001', 0.00, 10, 'Active');
