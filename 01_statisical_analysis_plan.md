# Statistical Analysis Plan

## Objective

Compare overall survival between levamisole plus fluorouracil and observation in patients with stage C colon cancer.

## Data Source

Historical clinical trial data from survival::colon.

## Analysis Population

- Total source participants: 929.
- Observation: 315.
- Combination therapy: 304.
- Analysis population: 619.
- Exclude the levamisole-only group from efficacy analyses.

## Endpoint

Overall survival measured in days.

- Event: Death.
- CNSR = 0: Death.
- CNSR = 1: Censored.
- Primary time point: Five years (1826.25 days).

## Statistical Methods

- Kaplan–Meier survival estimation with log-log confidence intervals.
- Absolute five-year survival difference with a 95% confidence interval using independent Greenwood variances.
- Two-sided log-rank test.
- Unadjusted Cox proportional hazards regression.
- Cox regression adjusted for age and sex.
- Schoenfeld residual tests.
- Efron method for tied event times.

Observation and female are the reference categories.

Supporting tests are descriptive without multiplicity adjustment.

## Missing Data

Do not impute missing survival times or event statuses. Stop the analysis if required source records are invalid.

## Reporting

Generate eight tables, two figures and one participant listing.

## Quality Control

Validate participant counts, treatment assignments, survival times, censoring indicators, statistical estimates and generated outputs.

## Software

R and the survival package.

## Scope

This is a retrospective educational SAP, not a prospective regulatory submission document.

