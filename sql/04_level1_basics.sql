-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 04_level1_basics.sql
-- Purpose: Perform basic exploratory analysis on cleaned loan data.
-- Analysis:
--   1. Preview cleaned loan records.
--   2. Identify total loans and issue date range.
--   3. Check missing values and numerical data ranges.
--   4. Analyse yearly loan volume, funded amount and interest rates.

--Preview of the first 10 records from the cleaned loans table
SELECT *
FROM loans_clean
LIMIT 10;


-- Checked total loans and the date range
SELECT
    COUNT(*) AS total_loans,
    MIN(issue_date) AS first_issue_date,
    MAX(issue_date) AS last_issue_date
FROM loans_clean;


--Checked data quality and missing values
SELECT
    COUNT(*) AS total_loans,

    COUNT(*) FILTER (WHERE grade IS NULL) AS missing_grade,

    COUNT(*) FILTER (WHERE dti IS NULL) AS missing_dti,

    COUNT(*) FILTER (WHERE annual_inc IS NULL) AS missing_annual_income,

    COUNT(*) FILTER (WHERE fico_low IS NULL) AS missing_fico,

    MIN(dti) AS minimum_dti,
    MAX(dti) AS maximum_dti,

    MIN(annual_inc) AS minimum_annual_income,
    MAX(annual_inc) AS maximum_annual_income

FROM loans_clean;


--Analysed loans and funded amounts by year

SELECT
    issue_year,
    COUNT(*) AS total_loans,
    ROUND(SUM(funded_amnt), 0) AS total_funded_amount,
    ROUND(AVG(int_rate), 2) AS average_interest_rate

FROM loans_clean

GROUP BY issue_year
ORDER BY issue_year;