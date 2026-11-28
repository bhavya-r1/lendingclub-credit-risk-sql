--VERIFIED STAGING TABLES
SELECT COUNT(*) FROM stg_accepted;

SELECT COUNT(*) FROM stg_rejected;

SELECT * FROM stg_accepted LIMIT 5;

SELECT * FROM stg_rejected LIMIT 5;



--CREATED CLEAN ACCEPTED LOAN TABLE
CREATE TABLE loans_clean AS
SELECT
    id::BIGINT AS loan_id,
    NULLIF(loan_amnt, '')::NUMERIC AS loan_amnt,
    NULLIF(funded_amnt, '')::NUMERIC AS funded_amnt,
    TRIM(term) AS term,
    SUBSTRING(term FROM '[0-9]+')::INT AS term_months,
    NULLIF(REPLACE(int_rate, '%', ''), '')::NUMERIC AS int_rate,
    grade,
    sub_grade,
    emp_length,
    home_ownership,
    NULLIF(annual_inc, '')::NUMERIC AS annual_inc,
    verification_status,
    TO_DATE(issue_d, 'Mon-YYYY') AS issue_date,
    EXTRACT(YEAR FROM TO_DATE(issue_d, 'Mon-YYYY'))::INT AS issue_year,
    loan_status,
    purpose,
    addr_state,
    NULLIF(dti, '')::NUMERIC AS dti,
    NULLIF(fico_range_low, '')::NUMERIC AS fico_low,
    NULLIF(fico_range_high, '')::NUMERIC AS fico_high,
    NULLIF(total_pymnt, '')::NUMERIC AS total_pymnt,
    NULLIF(total_rec_prncp, '')::NUMERIC AS total_rec_prncp,
    NULLIF(total_rec_int, '')::NUMERIC AS total_rec_int,
    NULLIF(recoveries, '')::NUMERIC AS recoveries,
    CASE
        WHEN loan_status IN (
            'Fully Paid',
            'Charged Off',
            'Default',
            'Does not meet the credit policy. Status:Fully Paid',
            'Does not meet the credit policy. Status:Charged Off'
        )
        THEN 1 ELSE 0
    END AS is_completed,
    CASE
        WHEN loan_status IN (
            'Charged Off',
            'Default',
            'Does not meet the credit policy. Status:Charged Off'
        )
        THEN 1 ELSE 0
    END AS is_bad
FROM stg_accepted
WHERE id ~ '^[0-9]+$';

ANALYZE loans_clean;



--CREATED CLEAN REJECTED APPLICATION TABLE
CREATE TABLE rejected_clean AS
SELECT
    TO_DATE(application_date, 'YYYY-MM-DD') AS app_date,
    EXTRACT(YEAR FROM TO_DATE(application_date, 'YYYY-MM-DD'))::INT AS app_year,
    NULLIF(amount_requested, '')::NUMERIC AS amount_requested,
    NULLIF(REPLACE(debt_to_income_ratio, '%', ''), '')::NUMERIC AS dti,
    NULLIF(risk_score, '')::NUMERIC AS risk_score,
    state,
    employment_length
FROM stg_rejected
WHERE application_date ~ '^\d{4}-\d{2}-\d{2}$';

ANALYZE rejected_clean;



--VERIFIED CLEAN TABLE RECORD COUNTS
SELECT COUNT(*) FROM rejected_clean;

SELECT COUNT(*) FROM loans_clean;



--PREVIEW OF CLEAN TABLES
SELECT * FROM loans_clean LIMIT 5;

SELECT * FROM rejected_clean LIMIT 5;


--ANALYSE LOAN STATUS AND FLAGS
SELECT
    loan_status,
    is_completed,
    is_bad,
    COUNT(*) AS total_loans
FROM loans_clean
GROUP BY
    loan_status,
    is_completed,
    is_bad
ORDER BY total_loans DESC;
