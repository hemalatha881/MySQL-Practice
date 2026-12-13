
USE salesdb;

-- ==========================================
-- 1. CTE (COMMON TABLE EXPRESSION)
-- ==========================================

-- Standalone CTE
-- Calculate total sales and last order date for each customer

WITH cte_total_sales AS
(
    SELECT
        customerid,
        SUM(sales) AS totalsales
    FROM orders
    GROUP BY customerid
),

cte_last_order AS
(
    SELECT
        customerid,
        MAX(orderdate) AS last_order
    FROM orders
    GROUP BY customerid
)

-- Combine CTE results with customer details
SELECT
    c.customerid,
    c.firstname,
    c.lastname,
    ctc.totalsales,
    clo.last_order
FROM customers c

LEFT JOIN cte_total_sales ctc
    ON c.customerid = ctc.customerid

LEFT JOIN cte_last_order clo
    ON c.customerid = clo.customerid;

-- ==========================================
-- 2. RECURSIVE CTE
-- ==========================================

-- Generate numbers from 1 to 20

WITH RECURSIVE series AS
(
    -- Anchor query
    SELECT 1 AS mynumber

    UNION ALL

    -- Recursive query
    SELECT mynumber + 1
    FROM series
    WHERE mynumber < 20
)

SELECT *
FROM series;

-- ==========================================
-- 3. VIEW
-- ==========================================

-- Create a view for monthly sales summary

CREATE VIEW view_summary AS
SELECT
    YEAR(orderdate) AS orderyear,
    MONTH(orderdate) AS ordermonth,
    SUM(sales) AS totalsales,
    COUNT(orderid) AS totalorders,
    SUM(quantity) AS totalquantities
FROM orders
GROUP BY YEAR(orderdate), MONTH(orderdate);

-- Display view data
SELECT *
FROM view_summary;

-- Delete view when no longer required
DROP VIEW view_summary;

-- ==========================================
-- 4. CTAS (CREATE TABLE AS SELECT)
-- ==========================================

-- Create a new table containing monthly order counts

CREATE TABLE data AS
SELECT
    YEAR(orderdate) AS orderyear,
    MONTHNAME(orderdate) AS month,
    COUNT(orderid) AS total
FROM orders
GROUP BY YEAR(orderdate), MONTH(orderdate);

-- Display the new table
SELECT *
FROM data;

-- ==========================================
-- 5. STORED PROCEDURES
-- ==========================================

USE mydatabase;

-- Create a stored procedure for customer summary

DELIMITER //

CREATE PROCEDURE getcustomer_summary()
BEGIN

    SELECT
        COUNT(*) AS totalcustomer,
        AVG(score) AS avgscore
    FROM customers
    WHERE country = 'usa';

END //

DELIMITER ;

-- Execute stored procedure
CALL getcustomer_summary();