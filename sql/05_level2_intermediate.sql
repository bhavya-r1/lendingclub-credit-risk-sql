-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 05_level2_intermediate.sql
-- Purpose: Analyse loan performance and borrower risk factors.
-- Analysis:
--   1. Loan status distribution.
--   2. Default rates by loan grade and term.
--   3. Default rates by loan purpose.
--   4. Default rates across DTI bands.
--   5. Default rates across annual income groups.
-- Techniques: Window Functions, CASE WHEN, Aggregations,
--              GROUP BY, HAVING and Filtering.

--Analysed loan status distribution
SELECT
    loan_status,
    COUNT(*) AS total_loans,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage

FROM loans_clean

GROUP BY loan_status
ORDER BY total_loans DESC;


--Calculated default rate by loan grade
SELECT
    grade,
    COUNT(*) AS total_completed_loans,

    SUM(is_bad) AS bad_loans,

    ROUND(
        SUM(is_bad) * 100.0 / COUNT(*),
        2
    ) AS default_rate_percentage

FROM loans_clean

WHERE is_completed = 1

GROUP BY grade
ORDER BY grade;


--Calculated default rate by loan term
SELECT
    term,
    COUNT(*) AS total_completed_loans,
    SUM(is_bad) AS bad_loans,

    ROUND(
        SUM(is_bad) * 100.0 / COUNT(*),
        2
    ) AS default_rate_percentage

FROM loans_clean

WHERE is_completed = 1

GROUP BY term
ORDER BY term;


--Analysed default rates by loan purpose
SELECT
    purpose,
    COUNT(*) AS total_completed_loans,
    SUM(is_bad) AS bad_loans,

    ROUND(
        SUM(is_bad) * 100.0 / COUNT(*),
        2
    ) AS default_rate_percentage

FROM loans_clean

WHERE is_completed = 1

GROUP BY purpose

HAVING COUNT(*) >= 5000

ORDER BY default_rate_percentage DESC;


--Analysed default rates by DTI bands
SELECT
    CASE
        WHEN dti < 10 THEN 'Low DTI (Below 10)'
        WHEN dti < 20 THEN 'Medium DTI (10-20)'
        WHEN dti < 30 THEN 'High DTI (20-30)'
        ELSE 'Very High DTI (30+)'
    END AS dti_band,

    COUNT(*) AS total_completed_loans,
    SUM(is_bad) AS bad_loans,

    ROUND(
        SUM(is_bad) * 100.0 / COUNT(*),
        2
    ) AS default_rate_percentage

FROM loans_clean

WHERE is_completed = 1
  AND dti IS NOT NULL
  AND dti >= 0

GROUP BY dti_band
ORDER BY MIN(dti);



--Analysed default rates by annual income groups
SELECT
    CASE
        WHEN annual_inc < 25000 THEN 'Low Income (Below 25K)'
        WHEN annual_inc < 50000 THEN 'Lower Middle Income (25K-50K)'
        WHEN annual_inc < 100000 THEN 'Middle Income (50K-100K)'
        WHEN annual_inc < 150000 THEN 'Upper Middle Income (100K-150K)'
        ELSE 'High Income (150K+)'
    END AS income_band,

    COUNT(*) AS total_completed_loans,
    SUM(is_bad) AS bad_loans,

    ROUND(
        SUM(is_bad) * 100.0 / COUNT(*),
        2
    ) AS default_rate_percentage

FROM loans_clean

WHERE is_completed = 1
  AND annual_inc IS NOT NULL
  AND annual_inc > 0

GROUP BY income_band
ORDER BY MIN(annual_inc);



