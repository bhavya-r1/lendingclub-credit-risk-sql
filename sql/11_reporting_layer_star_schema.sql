-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 11_reporting_layer_star_schema.sql
-- Purpose: Build reporting tables for Power BI dashboard development.
-- Operations:
--   1. Create year and grade dimension tables.
--   2. Build the main aggregated reporting table (dash_base).
--   3. Create DTI, income and FICO band reporting table.
--   4. Create loan status reporting table.
--   5. Validate reporting table records.
-- Output Tables:
--   dim_year, dim_grade, dash_base, dash_bands, dash_status.
-- Techniques: CREATE TABLE AS, DISTINCT, ROW_NUMBER,
--              CASE WHEN, Aggregations and UNION ALL.

--Create Year Dimension Table

CREATE TABLE IF NOT EXISTS dim_year AS
SELECT DISTINCT
    issue_year
FROM loans_clean
ORDER BY issue_year;



--Create Grade Dimension Table
CREATE TABLE IF NOT EXISTS dim_grade AS
SELECT
    grade,
    ROW_NUMBER() OVER (ORDER BY grade) AS grade_order
FROM (
    SELECT DISTINCT grade
    FROM loans_clean
    WHERE grade IS NOT NULL
) g;


-- Verify dim_year
SELECT *
FROM dim_year
ORDER BY issue_year;

-- Verify dim_grade
SELECT *
FROM dim_grade
ORDER BY grade_order;



--MAIN REPORTING TABLE (DASH_BASE)
CREATE TABLE dash_base AS
SELECT
    issue_year,
    grade,
    term_months,
    purpose,
    addr_state,

    COUNT(*) AS loans,

    SUM(funded_amnt) AS funded_amnt,

    SUM(int_rate) AS int_rate_sum,

    SUM(is_completed) AS completed_loans,

    SUM(is_bad) AS bad_loans,

    SUM(
        CASE
            WHEN is_completed = 1 THEN funded_amnt
        END
    ) AS completed_funded,

    SUM(
        CASE
            WHEN is_completed = 1 THEN total_pymnt
        END
    ) AS completed_pymnt

FROM loans_clean

GROUP BY
    issue_year,
    grade,
    term_months,
    purpose,
    addr_state;


SELECT COUNT(*) AS total_rows
FROM dash_base;


SELECT *
FROM dash_base
LIMIT 10;



--Create DTI, Income and FICO Band Table
CREATE TABLE IF NOT EXISTS dash_bands AS
SELECT
    issue_year,
    grade,

    CASE
        WHEN dti < 10 THEN '1) Under 10'
        WHEN dti < 20 THEN '2) 10 to 19.9'
        WHEN dti < 30 THEN '3) 20 to 29.9'
        WHEN dti >= 30 THEN '4) 30 and above'
        ELSE '5) Unknown'
    END AS dti_band,

    CASE
        WHEN annual_inc < 40000 THEN '1) Under 40K'
        WHEN annual_inc < 80000 THEN '2) 40K to 80K'
        WHEN annual_inc < 120000 THEN '3) 80K to 120K'
        WHEN annual_inc >= 120000 THEN '4) 120K and above'
        ELSE '5) Unknown'
    END AS income_band,

    CASE
        WHEN fico_low < 660 THEN '1) Under 660'
        WHEN fico_low < 700 THEN '2) 660 to 699'
        WHEN fico_low < 740 THEN '3) 700 to 739'
        WHEN fico_low >= 740 THEN '4) 740 and above'
        ELSE '5) Unknown'
    END AS fico_band,

    COUNT(*) AS loans,
    SUM(is_completed) AS completed_loans,
    SUM(is_bad) AS bad_loans

FROM loans_clean

GROUP BY 1, 2, 3, 4, 5;



--Create Loan Status Reporting Table
CREATE TABLE IF NOT EXISTS dash_status AS
SELECT
    issue_year,
    grade,
    loan_status,
    COUNT(*) AS loans
FROM loans_clean
GROUP BY
    issue_year,
    grade,
    loan_status;



SELECT 'dash_base' AS tbl, COUNT(*) AS total_rows
FROM dash_base

UNION ALL

SELECT 'dash_bands', COUNT(*)
FROM dash_bands

UNION ALL

SELECT 'dash_status', COUNT(*)
FROM dash_status;


SELECT 'dash_base' AS tbl, COUNT(*) AS total_rows
FROM dash_base

UNION ALL

SELECT 'dash_bands', COUNT(*)
FROM dash_bands

UNION ALL

SELECT 'dash_status', COUNT(*)
FROM dash_status;

