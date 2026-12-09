
-- =====================================================
-- MYSQL CASE STATEMENTS AND WINDOW FUNCTIONS
-- =====================================================

USE salesdb;

-- Display all orders
SELECT *
FROM orders;


-- =====================================================
-- 1. CASE STATEMENTS
-- =====================================================

-- CASE: Categorize sales based on their values
SELECT
    orderid,
    sales,
    CASE
        WHEN sales > 50 THEN 'High'
        WHEN sales > 20 THEN 'Medium'
        ELSE 'Low'
    END AS category
FROM orders;


-- Calculate total sales for each category
SELECT
    category,
    SUM(sales) AS total_sales
FROM
(
    SELECT
        sales,
        CASE
            WHEN sales > 50 THEN 'High'
            WHEN sales > 20 THEN 'Medium'
            ELSE 'Low'
        END AS category
    FROM orders
) AS t
GROUP BY category;


-- Count orders with sales greater than 30 for each customer
-- SUM(CASE WHEN...) counts rows that satisfy the condition
SELECT
    customerid,
    SUM(
        CASE
            WHEN sales > 30 THEN 1
            ELSE 0
        END
    ) AS qualifying_orders
FROM orders
GROUP BY customerid;


-- =====================================================
-- 2. OVER() AND PARTITION BY
-- =====================================================

-- Calculate overall sales across all orders
SELECT
    customerid,
    sales,
    SUM(sales) OVER() AS total_sales
FROM orders;


-- Calculate total sales separately for each customer
SELECT
    customerid,
    sales,
    SUM(sales) OVER(
        PARTITION BY customerid
    ) AS customer_total_sales
FROM orders;


-- =====================================================
-- 3. RANKING FUNCTIONS
-- =====================================================

-- RANK(): Assigns ranks based on sales
-- Equal sales values receive the same rank
-- Ranks are skipped after ties
SELECT
    orderid,
    sales,
    RANK() OVER(
        ORDER BY sales ASC
    ) AS rank_sales
FROM orders;


-- DENSE_RANK(): Assigns ranks without gaps
SELECT
    orderid,
    sales,
    DENSE_RANK() OVER(
        ORDER BY sales ASC
    ) AS dense_rank_sales
FROM orders;


-- =====================================================
-- 4. RUNNING TOTAL AND ROLLING TOTAL
-- =====================================================

-- Calculate sales in chronological order
SELECT
    orderdate,
    sales,
    SUM(sales) OVER(
        ORDER BY orderdate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM orders;


-- Calculate sales for the current row and next 2 rows
SELECT
    orderdate,
    sales,
    SUM(sales) OVER(
        ORDER BY orderdate
        ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING
    ) AS rolling_total
FROM orders;


-- =====================================================
-- 5. CHECK DUPLICATE ORDER IDS
-- =====================================================

-- Count how many times each orderid appears
SELECT
    orderid,
    COUNT(*) OVER(
        PARTITION BY orderid
    ) AS check_pk
FROM orders;


-- Find only duplicate order IDs
SELECT *
FROM
(
    SELECT
        orderid,
        COUNT(*) OVER(
            PARTITION BY orderid
        ) AS duplicate_count
    FROM orders
) AS t
WHERE duplicate_count > 1;


-- =====================================================
-- 6. ROW_NUMBER(), RANK(), DENSE_RANK()
-- =====================================================

-- ROW_NUMBER(): Assigns a unique row number
SELECT
    orderid,
    productid,
    sales,
    ROW_NUMBER() OVER(
        ORDER BY sales DESC
    ) AS rank_row
FROM orders;


-- RANK(): Gives the same rank to tied values and skips ranks
SELECT
    orderid,
    productid,
    sales,
    RANK() OVER(
        ORDER BY sales DESC
    ) AS rank_row
FROM orders;


-- DENSE_RANK(): Gives the same rank to tied values without gaps
SELECT
    orderid,
    productid,
    sales,
    DENSE_RANK() OVER(
        ORDER BY sales DESC
    ) AS rank_row
FROM orders;


-- =====================================================
-- 7. FIND THE LOWEST 2 CUSTOMERS BASED ON TOTAL SALES
-- =====================================================

-- Calculate total sales for each customer
-- ROW_NUMBER() assigns ranks from lowest sales to highest
SELECT
    customerid,
    total_sales,
    rank_customers
FROM
(
    SELECT
        customerid,
        SUM(sales) AS total_sales,
        ROW_NUMBER() OVER(
            ORDER BY SUM(sales) ASC
        ) AS rank_customers
    FROM orders
    GROUP BY customerid
) AS t
WHERE rank_customers <= 2;


-- =====================================================
-- 8. REMOVE DUPLICATE RECORDS FROM ORDERSARCHIVE
-- =====================================================

-- Display archived orders
SELECT *
FROM ordersarchive;


-- Keep only the latest record for each orderid
-- ROW_NUMBER() assigns 1 to the latest creationtime
SELECT *
FROM
(
    SELECT
        ROW_NUMBER() OVER(
            PARTITION BY orderid
            ORDER BY creationtime DESC
        ) AS rn,
        o.*
    FROM ordersarchive AS o
) AS t
WHERE rn = 1;


-- Display row numbers for all archived records
SELECT
    ROW_NUMBER() OVER(
        PARTITION BY orderid
        ORDER BY creationtime DESC
    ) AS rn,
    o.*
FROM ordersarchive AS o;


-- =====================================================
-- 9. NTILE() FUNCTION
-- =====================================================

-- Divide orders into 2 groups based on sales
-- Highest sales come first
SELECT
    orderid,
    sales,
    NTILE(2) OVER(
        ORDER BY sales DESC
    ) AS sales_bucket
FROM orders;


-- Divide orders into 3 sales categories
SELECT
    *,
    CASE
        WHEN b = 1 THEN 'High'
        WHEN b = 2 THEN 'Medium'
        WHEN b = 3 THEN 'Low'
    END AS sales_segmentation
FROM
(
    SELECT
        orderid,
        sales,
        NTILE(3) OVER(
            ORDER BY sales DESC
        ) AS b
    FROM orders
) AS t;


-- =====================================================
-- 10. CUME_DIST() FUNCTION
-- =====================================================

-- Calculate cumulative distribution based on product price
-- Higher prices come first
SELECT
    product,
    price,
    CUME_DIST() OVER(
        ORDER BY price DESC
    ) AS distribution_rank
FROM products;


-- Display products in the top 40% based on CUME_DIST()
SELECT *
FROM
(
    SELECT
        product,
        price,
        CUME_DIST() OVER(
            ORDER BY price DESC
        ) AS distribution_rank
    FROM products
) AS t
WHERE distribution_rank <= 0.4;


-- Display distribution as a percentage
SELECT
    *,
    CONCAT(ROUND(distribution_rank * 100, 2), '%') AS percentage
FROM
(
    SELECT
        product,
        price,
        CUME_DIST() OVER(
            ORDER BY price DESC
        ) AS distribution_rank
    FROM products
) AS t
WHERE distribution_rank <= 0.4;


-- =====================================================
-- 11. PERCENT_RANK() FUNCTION
-- =====================================================

-- Calculate relative rank of products based on price
SELECT
    product,
    price,
    PERCENT_RANK() OVER(
        ORDER BY price DESC
    ) AS percent_rank_value
FROM products;


-- Display products whose percent rank is 40% or below
SELECT
    *,
    CONCAT(ROUND(percent_rank_value * 100, 2), '%') AS percentage
FROM
(
    SELECT
        product,
        price,
        PERCENT_RANK() OVER(
            ORDER BY price DESC
        ) AS percent_rank_value
    FROM products
) AS t
WHERE percent_rank_value <= 0.4;


-- =====================================================
-- 12. LEAD() FUNCTION
-- =====================================================

-- LEAD(): Gets the value from the next row
SELECT
    orderid,
    sales,
    LEAD(sales) OVER(
        ORDER BY orderid
    ) AS next_sales
FROM orders;


-- Get the sales value from 2 rows ahead
-- Return 0 if there is no next 2nd row
SELECT
    orderid,
    sales,
    LEAD(sales, 2, 0) OVER(
        ORDER BY orderid
    ) AS next_2_sales
FROM orders;


-- =====================================================
-- 13. LAG() FUNCTION
-- =====================================================

-- LAG(): Gets the value from the previous row
SELECT
    orderid,
    sales,
    LAG(sales) OVER(
        ORDER BY orderid
    ) AS previous_sales
FROM orders;


-- Get the sales value from 2 rows before
-- Return 0 if there is no previous 2nd row
SELECT
    orderid,
    sales,
    LAG(sales, 2, 0) OVER(
        ORDER BY orderid
    ) AS previous_2_sales
FROM orders;
