-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 06_level3_advanced.sql
-- Purpose: Perform advanced credit risk analysis.
-- Analysis:
--   1. Analyse default rates across US states.
--   2. Compare default rates by loan grade and term.
--   3. Identify grades with above-average default rates.
-- Techniques: CTEs, FILTER, NULLIF, CROSS JOIN,
--              Conditional Filtering and Aggregations.

--Analysed default rates by state
WITH state_risk AS (
    SELECT
        addr_state,
        COUNT(*) AS total_completed_loans,
        SUM(is_bad) AS bad_loans,

        ROUND(
            SUM(is_bad) * 100.0 / COUNT(*),
            2
        ) AS default_rate_percentage

    FROM loans_clean

    WHERE is_completed = 1

    GROUP BY addr_state
)

SELECT *
FROM state_risk
ORDER BY default_rate_percentage DESC;


--Default rate by loan grade and term
SELECT
    grade,

    COUNT(*) FILTER (WHERE term_months = 36) AS loans_36_months,

    ROUND(
        COUNT(*) FILTER (WHERE term_months = 36 AND is_bad = 1)
        * 100.0 /
        NULLIF(COUNT(*) FILTER (WHERE term_months = 36), 0),
        2
    ) AS default_rate_36_months,

    COUNT(*) FILTER (WHERE term_months = 60) AS loans_60_months,

    ROUND(
        COUNT(*) FILTER (WHERE term_months = 60 AND is_bad = 1)
        * 100.0 /
        NULLIF(COUNT(*) FILTER (WHERE term_months = 60), 0),
        2
    ) AS default_rate_60_months

FROM loans_clean

WHERE is_completed = 1

GROUP BY grade
ORDER BY grade;


--Identified loan grades with above-average default rates 
WITH grade_risk AS (
    SELECT
        grade,
        COUNT(*) AS total_completed_loans,
        SUM(is_bad) AS bad_loans,

        ROUND(
            SUM(is_bad) * 100.0 / COUNT(*),
            2
        ) AS grade_default_rate

    FROM loans_clean
    WHERE is_completed = 1
    GROUP BY grade
),

portfolio_risk AS (
    SELECT
        ROUND(
            SUM(is_bad) * 100.0 / COUNT(*),
            2
        ) AS overall_default_rate

    FROM loans_clean
    WHERE is_completed = 1
)

SELECT
    g.grade,
    g.total_completed_loans,
    g.bad_loans,
    g.grade_default_rate,
    p.overall_default_rate

FROM grade_risk g

CROSS JOIN portfolio_risk p

WHERE g.grade_default_rate > p.overall_default_rate

ORDER BY g.grade_default_rate DESC;
