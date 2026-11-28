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