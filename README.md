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
10. **Reporting Layer & Fact Constellation Model:** Created dimension tables (dim_year, dim_grade) and reporting tables (dash_base, dash_bands, dash_status, and funnel_by_year) to support Power BI analysis through a shared-dimension fact constellation model.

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

### 2. Window Function – Year-over-Year Loan Growth using LAG()

```sql
WITH yearly_loans AS (
    SELECT
        issue_year,
        COUNT(*) AS total_loans
    FROM loans_clean
    GROUP BY issue_year
),

yearly_growth AS (
    SELECT
        issue_year,
        total_loans,
        LAG(total_loans) OVER (
            ORDER BY issue_year
        ) AS previous_year_loans
    FROM yearly_loans
)

SELECT
    issue_year,
    total_loans,
    previous_year_loans,
    ROUND(
        100.0 * (total_loans - previous_year_loans)
        / NULLIF(previous_year_loans, 0),
        2
    ) AS yoy_growth_pct
FROM yearly_growth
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

### Query 3: Loan Performance by Grade

The query evaluates completed loan performance across LendingClub grades using loan volume, average interest rate, default rate, and simplified net return.

| Grade | Completed Loans | Avg. Interest Rate (%) | Default Rate (%) | Net Return (%) |
|---|---:|---:|---:|---:|
| A | 235,193 | 7.11 | 6.04 | 5.40 |
| B | 393,102 | 10.68 | 13.40 | 5.26 |
| C | 382,323 | 14.02 | 22.44 | 2.76 |
| D | 201,657 | 17.71 | 30.38 | 0.53 |
| E | 94,192 | 21.11 | 38.43 | -1.24 |
| F | 32,306 | 24.88 | 45.15 | -3.90 |
| G | 9,326 | 27.54 | 49.67 | -8.56 |

**Key Finding:** Grades A and B demonstrate the strongest performance, combining lower default rates with positive net returns. Grade A has the lowest default rate (6.04%), while Grade B has the highest completed-loan volume (393,102). Grades E, F and G show negative net returns.

**Business Recommendation:** Prioritize lower-risk Grade A and B borrowers while applying stricter risk assessment to higher-risk grades. These findings reflect historical performance, not a guarantee of future returns.

*Note: Net return is a simplified measure based on payments received compared with funded amounts. It does not account for all lending and operational costs.*

## Data Model

The project uses a Fact Constellation Model in Power BI, connecting year and grade dimensions to the reporting tables.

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

## Machine Learning: Default Prediction Model

A Logistic Regression model was developed in `02_default_model.ipynb` to estimate default risk using a sample of 300,000 completed loans from the cleaned LendingClub dataset.

### Modeling Approach

- **Target:** `is_bad` (1 = bad loan/default; 0 = not classified as bad).
- **Sample:** 300,000 completed loans.
- **Predictors:** Loan grade, term, FICO score, debt-to-income ratio (DTI), annual income, loan amount, and interest rate.
- **Excluded field:** `issue_year` was used to create a time-based split, not as a model predictor.
- **Preprocessing:** Median imputation and standardization for numeric features; most-frequent imputation and one-hot encoding for loan grade.
- **Model:** Logistic Regression with balanced class weights.
- **Validation:** Training data from 2007–2015 and held-out test data from 2016–2018.

### Model Performance

| Metric | Test Result |
|---|---:|
| ROC-AUC | 0.691 |
| Precision | 34.3% |
| Recall | 60.8% |
| F1-score | 43.9% |

The model identifies approximately 60.8% of actual defaults in the test sample. Its precision of 34.3% means that some loans flagged as high risk do not ultimately fall into the dataset's bad-loan classification.

### Baseline and Hyperparameter Tuning

A most-frequent `DummyClassifier` was used as a baseline. It achieved 77.6% accuracy by predicting every test loan as non-default, but it detected no defaults and had a ROC-AUC of 0.500. Accuracy alone is therefore not a useful measure of default detection for this imbalanced target.

A five-fold `GridSearchCV` search tested Logistic Regression regularization values of 0.01, 0.1, 1, and 10. The selected value was **C = 10**, with a best cross-validation ROC-AUC of **0.708**. The tuned model's held-out test ROC-AUC remained approximately **0.691**, so tuning did not produce a meaningful improvement on the test set.

### Risk Decile Analysis

Test loans were ranked by predicted default risk and divided into ten groups. The actual default rate increased across the risk deciles:

| Risk Decile | Actual Default Rate |
|---:|---:|
| 1 (lowest predicted risk) | 4.9% |
| 2 | 9.7% |
| 3 | 12.9% |
| 4 | 16.6% |
| 5 | 19.8% |
| 6 | 22.4% |
| 7 | 27.6% |
| 8 | 30.0% |
| 9 | 34.5% |
| 10 (highest predicted risk) | 44.8% |

This increasing pattern indicates that the model ranks higher-risk loans above lower-risk loans in a useful way. The highest-risk decile had a 44.8% actual default rate, compared with 4.9% in the lowest-risk decile.

![Actual Default Rate by Predicted Risk Decile](risk_decile_default_rate.png)

The fitted pipeline was saved as `default_prediction_model.pkl`.

### Modeling Limitations

- The model uses a 300,000-row sample rather than the full completed-loan population.
- The test ROC-AUC of 0.691 indicates moderate discrimination, not certainty about an individual loan's outcome.
- The 34.3% precision means a substantial proportion of loans flagged by the selected classification threshold are not classified as bad loans.
- Hyperparameter tuning improved the cross-validation score but did not improve held-out test performance.
- The analysis uses historical LendingClub data from 2007–2018; relationships may differ in other periods or lending portfolios.
- The model is an analytical portfolio project, not a production credit decision system. Predictions should not be treated as causal explanations or used as the sole basis for lending decisions.
## Machine Learning: Default Prediction Model

A Logistic Regression model was developed in `02_default_model.ipynb` to estimate default risk using a sample of 300,000 completed loans from the cleaned LendingClub dataset.

### Modeling Approach

- **Target:** `is_bad` (1 = bad loan/default; 0 = not classified as bad).
- **Sample:** 300,000 completed loans.
- **Predictors:** Loan grade, term, FICO score, debt-to-income ratio (DTI), annual income, loan amount, and interest rate.
- **Excluded field:** `issue_year` was used to create a time-based split, not as a model predictor.
- **Preprocessing:** Median imputation and standardization for numeric features; most-frequent imputation and one-hot encoding for loan grade.
- **Model:** Logistic Regression with balanced class weights.
- **Validation:** Training data from 2007–2015 and held-out test data from 2016–2018.

### Model Performance

| Metric | Test Result |
|---|---:|
| ROC-AUC | 0.691 |
| Precision | 34.3% |
| Recall | 60.8% |
| F1-score | 43.9% |

The model identifies approximately 60.8% of actual defaults in the test sample. Its precision of 34.3% means that some loans flagged as high risk do not ultimately fall into the dataset's bad-loan classification.

### Baseline and Hyperparameter Tuning

A most-frequent `DummyClassifier` was used as a baseline. It achieved 77.6% accuracy by predicting every test loan as non-default, but it detected no defaults and had a ROC-AUC of 0.500. Accuracy alone is therefore not a useful measure of default detection for this imbalanced target.

A five-fold `GridSearchCV` search tested Logistic Regression regularization values of 0.01, 0.1, 1, and 10. The selected value was **C = 10**, with a best cross-validation ROC-AUC of **0.708**. The tuned model's held-out test ROC-AUC remained approximately **0.691**, so tuning did not produce a meaningful improvement on the test set.

### Risk Decile Analysis

Test loans were ranked by predicted default risk and divided into ten groups. The actual default rate increased across the risk deciles:

| Risk Decile | Actual Default Rate |
|---:|---:|
| 1 (lowest predicted risk) | 4.9% |
| 2 | 9.7% |
| 3 | 12.9% |
| 4 | 16.6% |
| 5 | 19.8% |
| 6 | 22.4% |
| 7 | 27.6% |
| 8 | 30.0% |
| 9 | 34.5% |
| 10 (highest predicted risk) | 44.8% |

This increasing pattern indicates that the model ranks higher-risk loans above lower-risk loans in a useful way. The highest-risk decile had a 44.8% actual default rate, compared with 4.9% in the lowest-risk decile.

![Actual Default Rate by Predicted Risk Decile](risk_decile_default_rate.png)

The fitted pipeline was saved as `default_prediction_model.pkl`.

### Modeling Limitations

- The model uses a 300,000-row sample rather than the full completed-loan population.
- The test ROC-AUC of 0.691 indicates moderate discrimination, not certainty about an individual loan's outcome.
- The 34.3% precision means a substantial proportion of loans flagged by the selected classification threshold are not classified as bad loans.
- Hyperparameter tuning improved the cross-validation score but did not improve held-out test performance.
- The analysis uses historical LendingClub data from 2007–2018; relationships may differ in other periods or lending portfolios.
- The model is an analytical portfolio project, not a production credit decision system. Predictions should not be treated as causal explanations or used as the sole basis for lending decisions.

## Key Business Findings

The analysis revealed several important credit risk patterns:

1. **Loan Grade:** Default rates increased significantly from Grade A to Grade G. Grade G loans with a 60-month term showed a 50.33% default rate.

2. **Loan Term:** Longer-term loans generally showed higher default rates across all loan grades.

3. **DTI Ratio:** Borrowers with a DTI ratio of 30 or above had a 29.17% default rate, compared with 14.93% for borrowers below 10.

4. **Credit Score:** Borrowers with FICO scores below 660 had a 30.88% default rate, compared with 9.66% for scores of 740 and above.

5. **Annual Income:** The default rate was 23.77% for borrowers earning below $40K, compared with 15.62% for those earning above $120K.

6. **Portfolio Return:** The dashboard reported a simplified net return of 2.86% based on completed-loan payment and funded amounts.

7. **State-Level Rejected Application Analysis:** The state-level analysis identified California as having the highest rejected application volume, with 3,242,169 applications, followed by Texas with 2,495,511 and Florida with 2,167,584.

New Jersey recorded the highest average requested loan amount among the top 10 states at $14,188.99, while Georgia had the lowest average risk score at 621.82.

8. **Annual Rejected Application Analysis**
- The highest rejected share was **95.04% in 2018**, while the lowest was **84.95% in 2013**.
- In 2018, the dataset recorded **9,496,782 rejected applications** compared with **495,242 accepted loans**.
- These figures represent a comparison of rejected applications by application year against accepted loans by issue year. Therefore, they should be interpreted as a rejected share, not an actual application rejection rate.

*Note: These results represent rejected application volumes and averages, not state-wise rejection rates.*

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

**Benchmark Limitation:** This improvement is based on one recorded test without documented execution plans or repeated benchmark measurements. Therefore, it should be treated as a preliminary observation rather than a conclusive benchmark. The partial index was created, but its performance improvement was not independently measured.

## Business Recommendations

Based on the analysis, the following strategies are recommended:

1. **Strengthen Risk Assessment:** Apply stricter credit evaluation to higher-risk Grade F and G borrowers.
2. **Prioritize Lower-Risk Borrowers:** Selectively prioritize Grade A and B borrowers with stronger credit profiles.
3. **Evaluate DTI and FICO:** Consider debt-to-income ratios and credit scores together when assessing borrower risk.
4. **Review Loan Terms:** Carefully evaluate longer-term loans due to their generally higher observed default rates.
5. **Monitor Portfolio Performance:** Regularly track default rates and loan returns to balance portfolio growth with credit risk.
6. **Rejected Application Analysis:** The annual comparison of accepted loans and rejected applications showed that rejected records substantially exceeded accepted loan records throughout 2007–2018.

- **Highest rejected share:** 95.04% in 2018.
- **Lowest rejected share:** 84.95% in 2013.
- **2018 rejected applications:** 9,496,782.
- **2018 accepted loans:** 495,242.

These recommendations are based on historical patterns observed in the dataset.

## Project Limitations

- The analysis is based on US LendingClub loan data from 2007–2018.
- Economic factors such as inflation, unemployment, and interest rate changes were not incorporated.
- Current loans were excluded from completed-loan performance calculations to avoid incomplete repayment outcomes.
- Vintage analysis may be affected by loan maturity, as newer loan cohorts have less repayment history.
- Net return is a simplified measure and does not account for all operational, servicing, and other costs.
- Annual accepted and rejected application comparisons may not align perfectly because accepted loans are grouped by issue year, while rejected applications are grouped by application year.
- Historical Growth Rate Limitation: Year-over-year loan growth percentages for the early years (2007–2009) may appear unusually high because they are calculated against very small initial loan volumes. These percentages should be interpreted with caution, as a small increase in loan count can produce a disproportionately large growth rate.
- Accepted and Rejected Data Comparison: The annual comparison uses accepted loans grouped by issue year and rejected applications grouped by application year. Since these dates represent different stages of the lending process, the calculated rejected share is an approximate comparison of annual records, not an exact application rejection rate.

### Loan Status Classification (`is_completed` and `is_bad`)

The project uses two binary flags to classify loan outcomes:

**1. `is_completed` – Completed Loan Flag**

- `1`: Fully Paid, Charged Off, Default, and policy-related Fully Paid or Charged Off loans.
- `0`: Current, Late, In Grace Period, and other statuses not included in the completed-loan classification.

**2. `is_bad` – Bad Loan Flag**

- `1`: Charged Off, Default, and Does not meet the credit policy. Status:Charged Off.
- `0`: Fully Paid, policy-related Fully Paid, Current, Late, In Grace Period, and other statuses not included in the bad-loan classification.

**Important:** Late and In Grace Period loans are not classified as bad loans in this analysis because they have not necessarily resulted in a final credit loss. They are also excluded from completed-loan performance calculations.

### Net Return Limitation

Net return is calculated as the difference between total payments received and funded amounts, divided by funded amounts. It represents a simplified cumulative return over the observed loan period and is not time-adjusted or annualized.

Therefore, returns across loans with different terms (36 months and 60 months) are not directly comparable. Longer-term loans may have had more time to generate repayments. The calculation also does not account for the timing of cash flows, servicing fees, operational expenses, or the time value of money.

A future improvement would be to calculate annualized returns using actual payment dates and cash-flow timing.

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

