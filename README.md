
# Credit Risk Portfolio Analysis & Data-Cleaning Audit

An end-to-end credit risk analytics project focused on auditability, transparent data cleaning and exposure-weighted risk segmentation, using a public practice dataset.

![Credit Risk Portfolio Analysis Dashboard](Credit%20Risk%20Portfolio%20Analysis.png)

## 1. Objectives
- **Goal:** Identify key drivers of loan default and defaulted principal.
- **Approach:** Keep the cleaning traceable, using audit flags for outliers and imputed rates.
- **Tools:** Excel (QA), SQL (segmentation and KPIs), Power BI (dashboard).

## 2. Dataset & Data-Cleaning Audit
- **Source:** [Credit Risk Dataset by Lao Tse, Kaggle](https://www.kaggle.com/datasets/laotse/credit-risk-dataset) (licence: CC0: Public Domain)
- The data is simulated and does not represent any real lender's portfolio.
- **Raw:** `credit_risk_dataset.csv` (32,581 rows × 12 columns)
- **Cleaned:** `credit_risk_cleaned_v2.csv` (32,416 rows × 16 columns)
- Amounts are shown in dollars.

| Step | Rule | Rows | Added column |
|---|---|---:|---|
| Deduplication | Removed exact duplicates | 165 | None |
| Age outliers | Nulled ages above 100 (123 to 144) | 5 | `age_outlier_flag` |
| Employment outliers | Nulled values above 60 or above age minus 14 | 2 | `emp_outlier_flag` |
| Rate imputation | Median rate per loan grade | 3,095 | `int_rate_missing_flag` |
| Missing employment length | Left as null | 887 | None |
| Feature engineering | LTI bands, upper limit included | 32,416 | `lti_band` |

### Median Rates Used for Imputation

| Grade | Rows filled | Median rate |
|---|---:|---:|
| A | 990 | 7.490% |
| B | 1,050 | 10.990% |
| C | 629 | 13.480% |
| D | 311 | 15.310% |
| E | 83 | 16.820% |
| F | 27 | 18.535% |
| G | 5 | 20.160% |

## 3. Portfolio KPIs
- **Total loans:** 32,416
- **Defaulted loans:** 7,089 (21.87%)
- **Total exposure:** $310.99M
- **Defaulted exposure:** $76.97M
- **Imputed rate rows:** 3,095 (9.55%)

## 4. Headline Findings
1. **Grade D is the largest source of defaulted principal:** $22.78M (29.59%) with a 59.06% default rate. Grade G defaults most often (98.44%) but holds only $1.10M (1.43%).
2. **Affordability cliff above 30% LTI:** default rates rise from 22.02% (20-30%) to 69.88% (30-50%). The 30-50% band holds $36.76M (47.76%).
3. **Prior bureau default:** 37.87% default rate against 18.43% for clean files.
4. **Loan intent:** Medical ($18.12M, 26.76%) and debt consolidation ($16.55M, 28.68%) carry the most defaulted principal.

## 5. Limitations
- Defaulted exposure is original principal, not net loss.
- `loan_percent_income` differs from `loan_amnt / person_income` by more than 2 percentage points in 282 rows.
- Grade G has only 64 loans.
- Findings are associations in simulated data, not proof of cause.

## 6. Repository Structure
```text
├── 01_risk_segmentation.sql
├── Credit Risk Portfolio Analysis.png
├── credit_risk_dataset.csv
├── credit_risk_cleaned_v2.csv
└── README.md
```

## 7. How to Reproduce
1. Load `credit_risk_cleaned_v2.csv` into a SQL database as `credit_risk` and run `01_risk_segmentation.sql`.
2. The Power BI file will be added later. The dashboard is shown above.
3. Filter on `int_rate_missing_flag = 0` to check results without imputed rates.

## Author

**Brian Banda**  
Economist | Credit Risk & Data Analytics Professional

[LinkedIn](https://linkedin.com/in/brianbanda-296233128) | [GitHub Profile](https://github.com/brianbanda1)
