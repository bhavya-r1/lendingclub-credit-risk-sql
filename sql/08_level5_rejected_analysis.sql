-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 08_level5_rejected_analysis.sql
-- Purpose: Analyse rejected loan applications and compare
--          accepted and rejected lending activity.
-- Analysis:
--   1. Analyse rejected applications by year.
--   2. Compare accepted and rejected records by year.
--   3. Create and verify the yearly funnel reporting table.
--   4. Identify states with the highest rejection volumes.
--   5. Analyse rejected applications by employment length.
-- Techniques: CTEs, FULL JOIN, COALESCE, NULLIF,
--              Aggregations and CREATE TABLE AS.

--Analysed rejected applications by year
SELECT
    app_year,
    COUNT(*) AS total_rejected_applications,
    ROUND(AVG(amount_requested), 2) AS average_requested_amount,
    ROUND(AVG(risk_score), 2) AS average_risk_score

FROM rejected_clean

GROUP BY app_year
ORDER BY app_year;


--Compare accepted and rejected applications by year
CREATE TABLE funnel_by_year AS

WITH accepted AS (
    SELECT
        issue_year AS year,
        COUNT(*) AS accepted_loans
    FROM loans_clean
    GROUP BY issue_year
),

rejected AS (
    SELECT
        app_year AS year,
        COUNT(*) AS rejected_applications
    FROM rejected_clean
    GROUP BY app_year
)

SELECT
    COALESCE(a.year, r.year) AS year,
    COALESCE(a.accepted_loans, 0) AS accepted_loans,
    COALESCE(r.rejected_applications, 0) AS rejected_applications,

    COALESCE(a.accepted_loans, 0)
        + COALESCE(r.rejected_applications, 0) AS total_records,

    ROUND(
        COALESCE(r.rejected_applications, 0) * 100.0 /
        NULLIF(
            COALESCE(a.accepted_loans, 0)
            + COALESCE(r.rejected_applications, 0),
            0
        ),
        2
    ) AS rejection_rate_percentage

FROM accepted a

FULL JOIN rejected r
    ON a.year = r.year

ORDER BY year;


--Verified the funnel_by_year table
SELECT *
FROM funnel_by_year
ORDER BY year;


--Top 10 states with the highest rejected applications

SELECT
    state,
    COUNT(*) AS total_rejected_applications,
    ROUND(AVG(amount_requested), 2) AS average_requested_amount,
    ROUND(AVG(risk_score), 2) AS average_risk_score

FROM rejected_clean

WHERE state IS NOT NULL

GROUP BY state

ORDER BY total_rejected_applications DESC

LIMIT 10;


--Rejected applications by employment length
SELECT
    employment_length,
    COUNT(*) AS total_rejected_applications,
    ROUND(AVG(amount_requested), 2) AS average_requested_amount,
    ROUND(AVG(risk_score), 2) AS average_risk_score

FROM rejected_clean

WHERE employment_length IS NOT NULL

GROUP BY employment_length

ORDER BY total_rejected_applications DESC;




