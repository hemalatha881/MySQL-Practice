
-- =====================================================
-- MYSQL PRACTICE - SET OPERATORS
--
-- Set Operators:
-- 1. UNION
-- 2. UNION ALL
-- 3. INTERSECT
-- 4. EXCEPT (alternative to MINUS)
--
-- Set operators combine the results of two SELECT queries.
-- =====================================================


-- Select the database
USE salesdb;


-- =====================================================
-- 1. UNION
-- =====================================================

-- UNION combines records from both SELECT queries.
-- Duplicate records are automatically removed.
--
-- Display first name and last name from both
-- customers and employees tables.

SELECT
    firstname,
    lastname
FROM customers

UNION

SELECT
    firstname,
    lastname
FROM employees;


-- =====================================================
-- 2. UNION WITH DIFFERENT COLUMN NAMES
-- =====================================================

-- Combine CustomerID and lastname from customers
-- with EmployeeID and lastname from employees.
--
-- Important:
-- Both queries have the same number of columns.
-- Corresponding columns must have compatible datatypes.
-- The column names in the final result come from the first SELECT.

SELECT
    CustomerID,
    lastname
FROM customers

UNION

SELECT
    EmployeeID,
    lastname
FROM employees;


-- =====================================================
-- 3. UNION WITH DIFFERENT COLUMN NAMES
-- =====================================================

-- Combine CustomerID and lastname from customers
-- with firstname and lastname from employees.
--
-- The first column contains customer IDs in the first query
-- and employee first names in the second query.
-- MySQL may convert compatible values to a common datatype.
-- This is syntactically possible but usually not meaningful.

SELECT
    CustomerID,
    lastname
FROM customers

UNION

SELECT
    firstname,
    lastname
FROM employees;


-- =====================================================
-- 4. UNION WITH DIFFERENT COLUMN ORDER
-- =====================================================

-- First query:
-- Column 1 = lastname
-- Column 2 = CustomerID
--
-- Second query:
-- Column 1 = firstname
-- Column 2 = lastname
--
-- UNION matches columns by position, NOT by column name.
-- This query may produce confusing results because
-- the corresponding columns represent different information.

SELECT
    lastname,
    CustomerID
FROM customers

UNION

SELECT
    firstname,
    lastname
FROM employees;


-- =====================================================
-- 5. UNION ALL
-- =====================================================

-- UNION ALL combines records from both tables.
-- Unlike UNION, it keeps duplicate records.
-- It is generally faster than UNION because
-- it does not remove duplicates.

SELECT
    firstname,
    lastname
FROM customers

UNION ALL

SELECT
    firstname,
    lastname
FROM employees;


-- =====================================================
-- 6. MINUS / EXCEPT
-- =====================================================

-- MINUS is used in Oracle, not MySQL.
-- MySQL supports EXCEPT from version 8.0.31.
--
-- Find names that exist in customers
-- but do not exist in employees.

-- Correct MySQL query (MySQL 8.0.31+):

SELECT
    firstname,
    lastname
FROM customers

EXCEPT

SELECT
    firstname,
    lastname
FROM employees;


-- =====================================================
-- 7. INTERSECT
-- =====================================================

-- INTERSECT returns only common records
-- that exist in both customers and employees.
--
-- Duplicate records are removed.

SELECT
    firstname,
    lastname
FROM customers

INTERSECT

SELECT
    firstname,
    lastname
FROM employees;


-- =====================================================
-- 8. DISPLAY ORDERSARCHIVE TABLE
-- =====================================================

-- Display all records from the ordersarchive table.

SELECT *
FROM ordersarchive;


-- =====================================================
-- 9. UNION - ORDERS AND ORDERSARCHIVE
-- =====================================================

-- Combine records from orders and ordersarchive.
-- UNION removes duplicate rows.
--
-- Both tables must have the same number of columns
-- with compatible datatypes in corresponding positions.

SELECT *
FROM orders

UNION

SELECT *
FROM ordersarchive;


-- =====================================================
-- 10. UNION ALL - ORDERS AND ORDERSARCHIVE
-- =====================================================

-- Combine all records from both tables.
-- Duplicate records are retained.

SELECT *
FROM orders

UNION ALL

SELECT *
FROM ordersarchive;


-- =====================================================
-- END OF SET OPERATORS PRACTICE
-- =====================================================
