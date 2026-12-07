
-- =====================================================
-- MYSQL FUNCTIONS
-- SINGLE ROW FUNCTIONS
-- =====================================================


-- =====================================================
-- 1. STRING FUNCTIONS
-- =====================================================

USE salesdb;

-- CONCAT(): Combines two or more strings
SELECT
    firstname,
    country,
    CONCAT(firstname, ' ', country) AS name_country
FROM customers;


-- UPPER(): Converts text into uppercase
SELECT
    firstname,
    country,
    UPPER(firstname) AS upper_name
FROM customers;


-- LOWER(): Converts text into lowercase
SELECT
    firstname,
    country,
    LOWER(country) AS lower_country
FROM customers;


-- Switch to MyDatabase
USE mydatabase;

-- Display all customer records
SELECT *
FROM customers;


-- TRIM(): Removes leading and trailing spaces
SELECT
    first_name,
    TRIM(first_name) AS trimmed_name
FROM customers;


-- Find names that contain extra spaces
SELECT
    first_name
FROM customers
WHERE first_name != TRIM(first_name);


-- LENGTH(): Returns the length of a string in bytes
SELECT
    first_name,
    LENGTH(first_name) AS name_length
FROM customers;


-- REPLACE(): Replaces specified characters in a string
SELECT
    '234-345-234' AS static_value,
    REPLACE('234-345-234', '-', '') AS replaced_value;


-- Find the length of a static string
SELECT LENGTH('jungkook') AS string_length;


-- Find the length of each customer's first name
SELECT
    first_name,
    LENGTH(first_name) AS name_length
FROM customers;


-- LEFT(): Returns characters from the left side
SELECT
    first_name,
    LEFT(first_name, 2) AS first_two_characters
FROM customers;


-- RIGHT(): Returns characters from the right side
SELECT
    first_name,
    RIGHT(first_name, 2) AS last_two_characters
FROM customers;


-- SUBSTRING(): Extracts characters from a string
-- Syntax: SUBSTRING(string, start_position, length)
SELECT
    first_name,
    SUBSTRING(first_name, 1, 3) AS first_three_characters,
    country,
    SUBSTRING(country, 2, 3) AS country_characters
FROM customers;


-- =====================================================
-- 2. NUMBER FUNCTIONS
-- =====================================================

-- ROUND(): Rounds a number to the specified decimal places

-- Round to 2 decimal places
SELECT
    3.516 AS num,
    ROUND(3.516, 2) AS round_2;

-- Round to 1 decimal place
SELECT
    3.516 AS num,
    ROUND(3.516, 1) AS round_1;

-- Round to 0 decimal places
SELECT
    3.516 AS num,
    ROUND(3.516, 0) AS round_0;


-- ABS(): Returns the absolute (positive) value
SELECT
    -10 AS num,
    ABS(-10) AS absolute_value;


-- =====================================================
-- 3. DATE AND TIME FUNCTIONS
-- =====================================================

USE salesdb;

-- Display all orders
SELECT *
FROM orders;


-- NOW(): Returns the current date and time
SELECT NOW();


-- CURDATE(): Returns the current date
-- CURTIME(): Returns the current time
SELECT
    CURDATE(),
    CURTIME();


-- DAY(): Extracts the day from a date
-- MONTH(): Extracts the month
-- YEAR(): Extracts the year
SELECT
    DAY('2026-12-03') AS day_value,
    MONTH('2026-12-03') AS month_value,
    YEAR('2026-12-03') AS year_value;


-- Extract the month from creationtime
SELECT
    creationtime,
    MONTH(creationtime) AS month_number
FROM orders;


-- DAYNAME(): Returns the full weekday name
-- MONTHNAME(): Returns the full month name
SELECT
    creationtime,
    DAYNAME(creationtime) AS day_name,
    MONTHNAME(creationtime) AS month_name
FROM orders;


-- Find orders placed in February
-- MONTH() = 2 means February
SELECT *
FROM orders
WHERE MONTH(orderdate) = 2;


-- DATE_FORMAT(): Formats a date into a specified string format
SELECT
    orderdate,
    DATE_FORMAT(orderdate, '%d') AS day_number,
    DATE_FORMAT(orderdate, '%M') AS full_month,
    DATE_FORMAT(orderdate, '%b') AS short_month,
    DATE_FORMAT(orderdate, '%Y') AS four_digit_year,
    DATE_FORMAT(orderdate, '%y') AS two_digit_year,
    DATE_FORMAT(orderdate, '%d-%m-%y') AS formatted_date
FROM orders;


-- More date and time functions
SELECT
    creationtime,

    -- Full weekday name
    DAYNAME(creationtime),

    -- Short weekday name
    DATE_FORMAT(creationtime, '%a'),

    -- Short month name
    DATE_FORMAT(creationtime, '%b'),

    -- Quarter of the year (1 to 4)
    QUARTER(creationtime),

    -- Four-digit year
    DATE_FORMAT(creationtime, '%Y'),

    -- Extract time in HH:MM:SS format
    TIME_FORMAT(creationtime, '%H:%i:%s'),

    -- AM or PM
    DATE_FORMAT(creationtime, '%p')

FROM orders;


-- Combine date and time parts into one formatted string
SELECT
    creationtime,

    CONCAT(
        'Day ',
        DATE_FORMAT(creationtime, '%a'),
        ' ',
        DATE_FORMAT(creationtime, '%b'),
        ' Q',
        QUARTER(creationtime),
        ' ',
        DATE_FORMAT(creationtime, '%Y'),
        ' ',
        TIME_FORMAT(creationtime, '%h:%i:%s'),
        ' ',
        DATE_FORMAT(creationtime, '%p')
    ) AS customer_format

FROM orders;


-- =====================================================
-- 4. TYPE CONVERSION FUNCTIONS
-- =====================================================

-- CAST(): Converts a value into another datatype
-- DECIMAL(10,2): Allows 10 total digits, including 2 decimal places
SELECT CAST('123.45' AS DECIMAL(10,2)) AS converted_value;


-- =====================================================
-- 5. DATE ADDITION AND SUBTRACTION
-- =====================================================

-- DATE_ADD(): Adds an interval to a date or time

-- Add 3 months to current date and time
SELECT DATE_ADD(NOW(), INTERVAL 3 MONTH);

-- Add 10 minutes
SELECT DATE_ADD(NOW(), INTERVAL 10 MINUTE);

-- Add 2 weeks to current date
SELECT DATE_ADD(CURDATE(), INTERVAL 2 WEEK);


-- =====================================================
-- 6. DATE DIFFERENCE
-- =====================================================

-- DATEDIFF(): Returns the difference between two dates in days
-- Result = First date - Second date
SELECT DATEDIFF('2026-02-01', '2025-06-10') AS days_difference;


-- =====================================================
-- 7. STRING TO DATE CONVERSION
-- =====================================================

-- STR_TO_DATE(): Converts a string into a date
-- %Y = Year, %m = Month, %d = Day
SELECT STR_TO_DATE('2026-11-30', '%Y-%m-%d') AS converted_date;


-- Check whether a string can be converted into a date
-- MySQL does not have a direct ISDATE() function

SELECT
    orderdate,

    -- Returns 1 if conversion succeeds, otherwise 0
    CASE
        WHEN STR_TO_DATE(orderdate, '%Y-%m-%d') IS NOT NULL
        THEN 1
        ELSE 0
    END AS is_valid,

    -- Convert the string into a date
    STR_TO_DATE(orderdate, '%Y-%m-%d') AS neworderdate

FROM
(
    SELECT '2025-08-23' AS orderdate
    UNION ALL
    SELECT '2025-08-21'
    UNION ALL
    SELECT '2025-08'
    UNION ALL
    SELECT 'abc'
) AS t;


-- =====================================================
-- 8. NULL HANDLING FUNCTIONS
-- =====================================================

USE salesdb;

-- Display shipping addresses
SELECT shipaddress
FROM orders;


-- IFNULL(): Replaces NULL with the specified value
SELECT
    shipaddress,
    IFNULL(shipaddress, 'Unknown') AS updated_address
FROM orders;


-- COALESCE(): Returns the first non-NULL value
SELECT COALESCE(NULL, 100, 200) AS result;

-- Returns NULL because all values are NULL
SELECT COALESCE(NULL, NULL, NULL) AS result;


-- Display all orders
SELECT *
FROM orders;


-- COALESCE(): Replaces NULL last names with an empty string
-- CONCAT(): Combines first name and last name
SELECT
    CONCAT(firstname, ' ', COALESCE(lastname, '')) AS full_name
FROM customers;


-- IS NULL: Finds records where score is NULL
SELECT *
FROM customers
WHERE score IS NULL;


-- IS NOT NULL: Finds records where score is not NULL
SELECT *
FROM customers
WHERE score IS NOT NULL;
