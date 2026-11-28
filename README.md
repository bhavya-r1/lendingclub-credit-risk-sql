# LendingClub Credit Risk & Loan Performance Analysis

An end-to-end data analytics project analyzing approximately **29.9 million loan records** using PostgreSQL, Python, and Power BI to evaluate credit risk, loan performance, borrower characteristics, and lending patterns.

## Project Overview

This project explores LendingClub's accepted and rejected loan data from 2007 to 2018.

The objective is to identify patterns associated with loan defaults, understand borrower risk, evaluate loan performance, and generate actionable business recommendations.

The project combines SQL-based data analysis, performance optimization, data modeling, and interactive Power BI dashboards.
## Dataset & Data Volume

**Source:** Kaggle – LendingClub Loan Data  
**Period:** 2007–2018

The project uses two datasets:

| Dataset | Records |
|---|---:|
| Accepted Loans | 2,260,668 |
| Rejected Loans | 27,648,741 |
| **Total** | **29,909,409** |

The accepted dataset contains loan applications that were funded, while the rejected dataset contains applications that were declined.

Both datasets were used to analyze lending patterns, borrower characteristics, credit risk, and loan performance.
## Tools & Technologies

| Tool | Purpose |
|---|---|
| Python | Data cleaning and preprocessing |
| PostgreSQL | Data storage, SQL analysis, and performance optimization |
| SQL | Data transformation, business analysis, and reporting |
| Power BI | Interactive dashboards and data visualization |
| Git & GitHub | Version control and project documentation |

## SQL Analysis Workflow

The project follows a structured data analytics workflow:

1. **Data Staging:** Loaded accepted and rejected loan datasets into PostgreSQL staging tables.
2. **Data Cleaning:** Handled data quality issues and prepared structured datasets for analysis.
3. **Basic SQL Analysis:** Explored loan distribution, borrower profiles, and lending trends.
4. **Intermediate Analysis:** Used filtering, aggregations, and CTEs to investigate loan patterns.
5. **Advanced Analysis:** Applied advanced SQL techniques to evaluate credit risk and loan performance.
6. **Window Functions:** Used ranking, LAG, and running calculations to analyze trends.
7. **Rejected Loan Analysis:** Examined patterns in rejected applications.
8. **Business Analysis:** Evaluated default rates, borrower risk segments, and loan returns.
9. **Performance Tuning:** Tested indexes and query execution performance.
10. **Reporting Layer:** Developed a star-schema reporting structure for Power BI.

## SQL Analysis Showcase
### 1. CTE – Identifying High-Risk Loan Grades

Used Common Table Expressions (CTEs) and CROSS JOIN to compare default rates across loan grades against the overall portfolio default rate.

```sql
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
```
### 2. Window Function – Year-over-Year Loan Growth

Used the `LAG()` window function to compare yearly loan volumes with the previous year and calculate the percentage growth.

```sql
WITH yearly_loans AS (
    SELECT
        issue_year,
        COUNT(*) AS total_loans,
        SUM(funded_amnt) AS total_funded_amount
    FROM loans_clean
    GROUP BY issue_year
)

SELECT
    issue_year,
    total_loans,
    total_funded_amount,

    LAG(total_loans) OVER (
        ORDER BY issue_year
    ) AS previous_year_loans,

    ROUND(
        (
            total_loans - LAG(total_loans) OVER (ORDER BY issue_year)
        ) * 100.0 /
        NULLIF(LAG(total_loans) OVER (ORDER BY issue_year), 0),
        2
    ) AS yoy_loan_growth_percentage

FROM yearly_loans
ORDER BY issue_year;
```
### 3. Business Analysis – Loan Performance by Grade

Analysed completed loans across different grades using SQL aggregations to calculate average interest rates, default rates and simplified net returns.

```sql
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
```

**Note:** Net return is a simplified measure based on payments received compared with funded amounts. It does not account for all lending and operational costs.

## Data Model

The project uses a shared-dimension data model in Power BI, connecting year and grade dimensions to the reporting tables.

![LendingClub Data Model](screenshots/lendingclub_reporting_data_model.png)

## Power BI Dashboard

An interactive three-page Power BI dashboard was developed to visualize loan performance and credit risk.

### 1. Portfolio Overview
- Overall loan portfolio performance
- Total loans and funded amount
- Lending trends over time
- Key portfolio performance indicators

### 2. Risk Deep Dive
- Default rate by loan grade and term
- Default rate by DTI band
- Default rate by annual income
- Default rate by FICO score
- Net return analysis

### 3. Approval Funnel
- Accepted versus rejected loan applications
- Application trends by year
- Loan approval and rejection patterns

## Key Business Findings

The analysis revealed several important credit risk patterns:

1. **Loan Grade:** Default rates increased significantly from Grade A to Grade G. Grade G loans with a 60-month term showed a 50.33% default rate.

2. **Loan Term:** Longer-term loans generally showed higher default rates across all loan grades.

3. **DTI Ratio:** Borrowers with a DTI ratio of 30 or above had a 29.17% default rate, compared with 14.92% for borrowers below 10.

4. **Credit Score:** Borrowers with FICO scores below 660 had a 30.89% default rate, compared with 9.66% for scores of 740 and above.

5. **Annual Income:** The default rate was 22.77% for borrowers earning below $40K, compared with 15.62% for those earning above $120K.

6. **Portfolio Return:** The dashboard reported a simplified net return of 2.86% based on completed-loan payment and funded amounts.

## SQL Performance Optimization

Performance tuning was performed in PostgreSQL to improve query efficiency.

### Indexing Techniques
- Created a composite index on `grade` and `issue_year`.
- Created a partial index on `grade` and `term_months` for completed loans.
- Used `ANALYZE` to update table statistics.
- Used `EXPLAIN ANALYZE` to evaluate query execution performance.

### Performance Result

| Metric | Before Indexing | After Indexing |
|---|---:|---:|
| Execution Time | 18.581 ms | 11.709 ms |

**Result:** The tested query became approximately 37% faster after indexing.

## Business Recommendations

Based on the analysis, the following strategies are recommended:

1. **Strengthen Risk Assessment:** Apply stricter credit evaluation to higher-risk Grade F and G borrowers.
2. **Prioritize Lower-Risk Borrowers:** Selectively prioritize Grade A and B borrowers with stronger credit profiles.
3. **Evaluate DTI and FICO:** Consider debt-to-income ratios and credit scores together when assessing borrower risk.
4. **Review Loan Terms:** Carefully evaluate longer-term loans due to their generally higher observed default rates.
5. **Monitor Portfolio Performance:** Regularly track default rates and loan returns to balance portfolio growth with credit risk.

These recommendations are based on historical patterns observed in the dataset.

## Project Limitations

- The analysis is based on US LendingClub loan data from 2007–2018.
- Economic factors such as inflation, unemployment, and interest rate changes were not incorporated.
- Current loans were excluded from completed-loan performance calculations to avoid incomplete repayment outcomes.
- Vintage analysis may be affected by loan maturity, as newer loan cohorts have less repayment history.
- Net return is a simplified measure and does not account for all operational, servicing, and other costs.
- Annual accepted and rejected application comparisons may not align perfectly because accepted loans are grouped by issue year, while rejected applications are grouped by application year.

## How to Run the Project

Follow these steps to reproduce the analysis:

1. Clone this GitHub repository.
2. Download the accepted and rejected LendingClub datasets from Kaggle.
3. Place the downloaded files in the project's `data` folder.
4. Install PostgreSQL and create a database named `lendingclub_db`.
5. Use the Python scripts for the required data preprocessing.
6. Execute the SQL scripts in the `sql` folder in their appropriate order, from staging and cleaning through analysis and reporting.
7. Connect the reporting tables to Power BI.
8. Open `LendingClub_Credit_Risk_Analysis.pbix` to explore the interactive dashboard.

**Note:** The original loan datasets are not included in this repository because of their large file sizes.

## Business Problem

Lending institutions face challenges in identifying borrowers who are more likely to default and maintaining a healthy loan portfolio.

This project investigates the following business questions:

1. Which loan grades and borrower characteristics are associated with higher default rates?
2. How do loan terms, income, credit scores, and DTI ratios relate to loan performance?
3. What patterns can be identified in accepted and rejected loan applications?

The goal is to use historical lending data to identify risk patterns and support better credit assessment and lending decisions.

### Dashboard Preview

#### 1. Portfolio Overview

![Portfolio Overview](screenshots/Portfolio-overview.png)

#### 2. Risk Deep Dive

![Risk Deep Dive](screenshots/Risk-deep-dive.png)

#### 3. Approval Funnel

![Approval Funnel](screenshots/Approval-funnel.png)

