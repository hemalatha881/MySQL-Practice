
-- ==========================================
-- INDEXING AND STORAGE
-- ==========================================

USE mydatabase;

-- 1. B-TREE INDEX
-- Create an index on employee salary
CREATE INDEX idx_salary
ON employees(salary);

-- Search using indexed column
SELECT *
FROM employees
WHERE salary > 50000;


-- 2. INDEX PAGE
-- Display index information
SHOW INDEX FROM employees;

-- Check table storage details
SHOW TABLE STATUS
WHERE Name = 'employees';


-- 3. CLUSTERED AND NON-CLUSTERED INDEX

-- Primary Key acts as clustered index in InnoDB
-- Assuming employeeid is the Primary Key

-- Create secondary (non-clustered) index
CREATE INDEX idx_department
ON employees(department);

-- Display all indexes
SHOW INDEX FROM employees;


-- 4. ROW STORE
-- MySQL InnoDB uses row-oriented storage

CREATE TABLE employee_rowstore
(
    empid INT PRIMARY KEY,
    empname VARCHAR(50),
    department VARCHAR(50),
    salary INT
) ENGINE = InnoDB;

-- Insert sample records
INSERT INTO employee_rowstore
VALUES
(1, 'Rahul', 'HR', 30000),
(2, 'Maria', 'IT', 50000),
(3, 'John', 'Sales', 40000);

-- Retrieve complete rows
SELECT *
FROM employee_rowstore;


-- 5. COLUMN-ORIENTED DATA EXAMPLE
-- MySQL InnoDB does not support native columnstore indexes.
-- This table stores only selected columns for analysis.

CREATE TABLE employee_salary_analysis AS
SELECT empid, salary
FROM employee_rowstore;

-- Perform salary analysis
SELECT
    AVG(salary) AS average_salary,
    MAX(salary) AS highest_salary,
    MIN(salary) AS lowest_salary
FROM employee_salary_analysis;


-- 6. DROP INDEX
DROP INDEX idx_salary ON employees;

DROP INDEX idx_department ON employees;
