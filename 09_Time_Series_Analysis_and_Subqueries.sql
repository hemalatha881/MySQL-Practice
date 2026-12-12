
-- =====================================================
-- MYSQL TIME SERIES ANALYSIS
-- =====================================================

USE salesdb;

-- Display order details with month number
SELECT
    orderid,
    orderdate,
    MONTH(orderdate) AS order_month,
    sales
FROM orders;


-- =====================================================
-- 1. MONTHLY SALES ANALYSIS
-- =====================================================

-- Calculate total sales for each month
SELECT
    MONTH(orderdate) AS order_month,
    SUM(sales) AS total_sales
FROM orders
GROUP BY MONTH(orderdate);


-- Better approach: Group by year and month
-- This avoids combining January from different years
SELECT
    YEAR(orderdate) AS order_year,
    MONTH(orderdate) AS order_month,
    SUM(sales) AS total_sales
FROM orders
GROUP BY
    YEAR(orderdate),
    MONTH(orderdate)
ORDER BY
    order_year,
    order_month;


-- =====================================================
-- 2. FIRST_VALUE() AND LAST_VALUE()
-- =====================================================

-- FIRST_VALUE(): Returns the first sales value
-- based on the specified order
SELECT
    sales,
    orderid,
    FIRST_VALUE(sales) OVER(
        ORDER BY orderid
    ) AS first_sales
FROM orders;


-- LAST_VALUE(): Returns the last value in the window frame
-- Here, the default frame ends at the current row
SELECT
    sales,
    orderid,
    LAST_VALUE(sales) OVER(
        ORDER BY orderid
    ) AS last_sales
FROM orders;


-- To get the last sales value across all orders,
-- extend the window frame to the last row
SELECT
    sales,
    orderid,
    LAST_VALUE(sales) OVER(
        ORDER BY orderid
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS last_sales
FROM orders;


-- =====================================================
-- 3. FIRST_VALUE(), LAST_VALUE(), MIN(), MAX()
-- =====================================================

-- Find lowest and highest sales for each product
SELECT
    orderid,
    productid,
    sales,

    -- Lowest sales for each product
    FIRST_VALUE(sales) OVER(
        PARTITION BY productid
        ORDER BY sales ASC
    ) AS lowest_sales,

    -- Highest sales for each product
    LAST_VALUE(sales) OVER(
        PARTITION BY productid
        ORDER BY sales ASC
        ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING
    ) AS largest_sales,

    -- Highest sales using FIRST_VALUE()
    FIRST_VALUE(sales) OVER(
        PARTITION BY productid
        ORDER BY sales DESC
    ) AS highest_sales,

    -- Minimum sales for each product
    MIN(sales) OVER(
        PARTITION BY productid
    ) AS lowest,

    -- Maximum sales for each product
    MAX(sales) OVER(
        PARTITION BY productid
    ) AS highest,

    -- Difference between current sales and lowest sales
    sales - FIRST_VALUE(sales) OVER(
        PARTITION BY productid
        ORDER BY sales ASC
    ) AS sales_difference

FROM orders;


-- =====================================================
-- 4. INFORMATION_SCHEMA
-- =====================================================

-- Display information about database columns
SELECT *
FROM information_schema.columns;


-- =====================================================
-- MYSQL SUBQUERIES
-- =====================================================

-- Subqueries can be used inside:
-- SELECT
-- FROM
-- WHERE
-- JOIN


-- =====================================================
-- 5. SCALAR SUBQUERY
-- =====================================================

-- A scalar subquery returns a single value
-- Find average sales
SELECT AVG(sales)
FROM orders;


-- Use a scalar subquery in SELECT
-- Display total number of orders for every product
SELECT
    productid,
    product,
    price,
    (SELECT COUNT(*) FROM orders) AS total_orders
FROM products;


-- =====================================================
-- 6. MULTI-ROW SUBQUERY
-- =====================================================

-- Returns multiple customer IDs
SELECT customerid
FROM orders;


-- Display all products
SELECT *
FROM products;


-- =====================================================
-- 7. TABLE SUBQUERY / DERIVED TABLE
-- =====================================================

-- Calculate average product price using a window function
-- Display products whose prices are above average
SELECT *
FROM
(
    SELECT
        productid,
        price,
        AVG(price) OVER() AS avg_price
    FROM products
) AS t
WHERE price > avg_price;


-- Another method: Use a scalar subquery in WHERE
SELECT
    productid,
    price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);


-- =====================================================
-- 8. SUBQUERY WITH JOIN
-- =====================================================

-- Count orders for each customer
-- Join the result with the customers table
SELECT
    c.*,
    o.total_orders
FROM customers AS c
LEFT JOIN
(
    SELECT
        customerid,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customerid
) AS o
ON c.customerid = o.customerid;


-- =====================================================
-- 9. SUBQUERY IN WHERE CLAUSE
-- =====================================================

-- Find products whose prices are above average
SELECT
    productid,
    price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);


-- Find orders belonging to customers from Germany
SELECT *
FROM orders
WHERE customerid IN
(
    SELECT customerid
    FROM customers
    WHERE country = 'Germany'
);


-- =====================================================
-- 10. ANY OPERATOR
-- =====================================================

-- Find female employees whose salary is greater
-- than at least one male employee's salary
SELECT
    employeeid,
    firstname,
    salary
FROM employees
WHERE gender = 'f'
AND salary > ANY
(
    SELECT salary
    FROM employees
    WHERE gender = 'm'
);


-- =====================================================
-- 11. ALL OPERATOR
-- =====================================================

-- Find female employees whose salary is greater
-- than every male employee's salary
SELECT
    employeeid,
    firstname,
    salary
FROM employees
WHERE gender = 'f'
AND salary > ALL
(
    SELECT salary
    FROM employees
    WHERE gender = 'm'
);


-- =====================================================
-- 12. CORRELATED AND NON-CORRELATED SUBQUERIES
-- =====================================================

-- CORRELATED SUBQUERY:
-- The inner query refers to the outer query
-- Find orders belonging to customers from Germany

SELECT *
FROM orders AS o
WHERE EXISTS
(
    SELECT *
    FROM customers AS c
    WHERE c.country = 'Germany'
    AND o.customerid = c.customerid
);
