-- Project: LendingClub Credit Risk & Loan Performance Analysis
-- Script: 10_level7_performance_tuning.sql
-- Purpose: Evaluate and improve PostgreSQL query performance.
-- Operations:
--   1. Check duplicate loan IDs.
--   2. Measure baseline query execution time.
--   3. Create a composite index on grade and issue_year.
--   4. Update table statistics using ANALYZE.
--   5. Compare query execution after indexing.
--   6. Create a partial index for completed loans.
--   7. Evaluate completed-loan aggregation performance.
-- Techniques: EXPLAIN ANALYZE, Composite Indexing,
--              Partial Indexing and ANALYZE.

--Check duplicate loan IDs
SELECT
    loan_id,
    COUNT(*) AS duplicate_count
FROM loans_clean
GROUP BY loan_id
HAVING COUNT(*) > 1;

EXPLAIN ANALYZE
SELECT COUNT(*)
FROM loans_clean
WHERE grade = 'C'
  AND issue_year = 2015;


-- Create an index on grade and issue_year
CREATE INDEX idx_loans_grade_year
ON loans_clean (grade, issue_year);


-- Update table statistics
ANALYZE loans_clean;


-- AFTER creating the index
EXPLAIN ANALYZE
SELECT COUNT(*)
FROM loans_clean
WHERE grade = 'C'
  AND issue_year = 2015;


--PARTIAL INDEX FOR COMPLETED LOANS
CREATE INDEX idx_loans_completed
ON loans_clean (grade, term_months)
WHERE is_completed = 1;

ANALYZE loans_clean;

EXPLAIN ANALYZE
SELECT
    grade,
    term_months,
    COUNT(*)
FROM loans_clean
WHERE is_completed = 1
GROUP BY grade, term_months;