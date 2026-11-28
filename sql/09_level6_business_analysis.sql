-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 09_level6_business_analysis.sql
-- Purpose: Evaluate loan profitability and borrower risk
--          to generate actionable business insights.
-- Analysis:
--   1. Calculate simplified net return by loan grade.
--   2. Identify loan segments by return and default rate.
--   3. Analyse default rates by home ownership and
--      verification status.
-- Techniques: Aggregations, GROUP BY, HAVING and
--  Calculated Business Metrics.

--Calculated net return by loan grade

SELECT
    grade,

    COUNT(*) AS completed_loans,

    ROUND(AVG(int_rate), 2) AS avg_int_rate_pct,

    ROUND(
        100.0 * SUM(is_bad) / COUNT(*),
        2
    ) AS default_rate_pct,

    ROUND(
        100.0 * (SUM(total_pymnt) - SUM(funded_amnt))
        / SUM(funded_amnt),
        2
    ) AS net_return_pct

FROM loans_clean

WHERE is_completed = 1

GROUP BY grade

ORDER BY grade;


--Identified best and worst loan segments
SELECT
    grade,
    term_months,
    purpose,

    COUNT(*) AS completed_loans,

    ROUND(
        100.0 * SUM(is_bad) / COUNT(*),
        2
    ) AS default_rate_pct,

    ROUND(
        100.0 * (SUM(total_pymnt) - SUM(funded_amnt))
        / SUM(funded_amnt),
        2
    ) AS net_return_pct

FROM loans_clean

WHERE is_completed = 1

GROUP BY grade, term_months, purpose

HAVING COUNT(*) >= 3000

ORDER BY net_return_pct DESC;


--Analysed default rates by home ownership and verification status
SELECT
    home_ownership,
    verification_status,

    COUNT(*) AS completed_loans,

    ROUND(
        100.0 * SUM(is_bad) / COUNT(*),
        2
    ) AS default_rate_pct

FROM loans_clean

WHERE is_completed = 1

GROUP BY home_ownership, verification_status

HAVING COUNT(*) >= 5000

ORDER BY default_rate_pct DESC;
