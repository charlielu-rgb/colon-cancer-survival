# Statistical Analysis Plan (SAP)

## 1. Study Objective

Compare overall survival between levamisole plus fluorouracil and observation in patients with stage C colon cancer.

## 2. Data Source

Historical clinical trial data from the R `survival::colon` dataset.

## 3. Analysis Population

- Observation: 315 participants.
- Combination therapy: 304 participants.
- Total: 619 participants.
- Exclude the levamisole-only treatment group.

## 4. Primary Endpoint

Overall survival, measured from the source follow-up time.

- Event: Death.
- Censoring: No recorded death during follow-up.
- Primary time point: Five years.

## 5. Statistical Methods

- Kaplan–Meier estimation of survival probabilities.
- Absolute difference in five-year survival with 95% confidence interval.
- Log-rank test for survival comparison.
- Unadjusted and adjusted Cox proportional hazards regression.
- Schoenfeld residual test for proportional hazards.
- Two-sided significance level of 0.05.

## 6. Missing Data

Report missing values. Use complete cases for adjusted regression when required. No missing survival times or event statuses will be imputed.

## 7. Statistical Reporting

Generate tables, listings and figures summarizing:

- Patient characteristics.
- Survival probabilities.
- Treatment effect estimates.
- Kaplan–Meier survival curves.
- Model diagnostics.

## 8. Quality Control

Verify participant counts, treatment assignments, event status, censoring indicators and statistical estimates.

## 9. Software

R and the `survival` package.

## 10. Study Scope

This retrospective SAP supports an educational clinical biostatistics project using selected SDTM and ADaM conventions. It is not a prospective regulatory submission document.
