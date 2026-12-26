-- 01_risk_segmentation.sql
-- Source table: credit_risk (load credit_risk_cleaned_v2.csv under this name)
-- loan_status: 1 = default, 0 = non-default
-- "Defaulted exposure" = original principal of defaulted loans (not net loss)

-- 1. Portfolio KPIs
SELECT
    COUNT(*)                                                       AS total_loans,
    SUM(loan_status)                                               AS defaulted_loans,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2)                  AS default_rate_pct,
    SUM(loan_amnt)                                                 AS total_exposure,
    SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)       AS defaulted_exposure,
    SUM(int_rate_missing_flag)                                     AS imputed_rate_rows
FROM credit_risk;

-- 2. Risk by loan grade
SELECT
    loan_grade,
    COUNT(*)                                                       AS loans,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2)                  AS default_rate_pct,
    SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)       AS defaulted_exposure,
    ROUND(100.0 * SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)
          / SUM(SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)) OVER (), 2)
                                                                   AS share_of_defaulted_pct
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

-- 3. Risk by loan-to-income band
SELECT
    lti_band,
    COUNT(*)                                                       AS loans,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2)                  AS default_rate_pct,
    SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)       AS defaulted_exposure,
    ROUND(100.0 * SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)
          / SUM(SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)) OVER (), 2)
                                                                   AS share_of_defaulted_pct
FROM credit_risk
GROUP BY lti_band
ORDER BY CASE lti_band
    WHEN '<=10%'  THEN 1
    WHEN '10-20%' THEN 2
    WHEN '20-30%' THEN 3
    WHEN '30-50%' THEN 4
    ELSE 5
END;

-- 4. Grade x LTI matrix: default rate (%)
SELECT
    loan_grade,
    ROUND(100.0 * AVG(CASE WHEN lti_band = '<=10%'  THEN 1.0 * loan_status END), 2) AS lti_up_to_10,
    ROUND(100.0 * AVG(CASE WHEN lti_band = '10-20%' THEN 1.0 * loan_status END), 2) AS lti_10_to_20,
    ROUND(100.0 * AVG(CASE WHEN lti_band = '20-30%' THEN 1.0 * loan_status END), 2) AS lti_20_to_30,
    ROUND(100.0 * AVG(CASE WHEN lti_band = '30-50%' THEN 1.0 * loan_status END), 2) AS lti_30_to_50,
    ROUND(100.0 * AVG(CASE WHEN lti_band = '>50%'   THEN 1.0 * loan_status END), 2) AS lti_over_50
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

-- 5. Prior bureau default
SELECT
    cb_person_default_on_file,
    COUNT(*)                                                       AS loans,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2)                  AS default_rate_pct,
    SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)       AS defaulted_exposure
FROM credit_risk
GROUP BY cb_person_default_on_file
ORDER BY cb_person_default_on_file;

-- 6. Loan intent, largest defaulted exposure first
SELECT
    loan_intent,
    COUNT(*)                                                       AS loans,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2)                  AS default_rate_pct,
    SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END)       AS defaulted_exposure
FROM credit_risk
GROUP BY loan_intent
ORDER BY defaulted_exposure DESC;
