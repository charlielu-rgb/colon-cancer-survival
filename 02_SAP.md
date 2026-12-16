# Statistical analysis plan

## ONC01 — Overall survival in stage C colon cancer

**Version 1.0, 13 December 2026. Retrospective educational analysis.** The analyst had already examined the outcomes when writing this plan. The analysis choices belong to this portfolio project. No sponsor approval or prospective registration applies.

### 1. Objective and source

Estimate how five-year overall survival differs between levamisole plus fluorouracil and observation. Use the historical [survival package colon dataset](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/colon.html), tested with version 3.8-3. The dataset fixes the available sample. The project involves no prospective sample size calculation, interim analysis or stopping rule.

### 2. Population and endpoint

| Component | Definition |
|---|---|
| Population | All available participants assigned to the two groups of interest. Count all three groups in participant accounting. |
| Treatment contrast | Combination minus observation for survival probabilities. Combination relative to observation for hazards. |
| Endpoint | Days to death from any cause or censoring, using the supplied mortality follow-up clock. |
| Primary summary | Absolute difference in Kaplan–Meier estimates at 1,826.25 days, expressed in percentage points. |
| Other events | Recurrence neither ends overall survival follow-up nor counts as death. Retain recorded follow-up regardless of treatment changes. |

No reliable dosing, discontinuation or rescue therapy histories exist in this extract. The recorded group serves as the assignment proxy. A complete protocol-level intercurrent event strategy and original intention-to-treat population cannot be reconstructed.

### 3. Data conventions

Check that each source identifier has one recurrence and one death-endpoint row. Require agreement on treatment, age and sex. Select etype 2 regardless of whether death occurred. Death corresponds to status 1 and ADTTE.CNSR 0. Status 0 corresponds to right censoring at the supplied time and CNSR 1. Keep exact times in days, with 365.25 days per display year. Do not derive calendar dates or reasons for censoring.

Create ADSL for all 929 participants. Flag the 619 members of the comparison population. Use one ADTTE row per participant and restrict efficacy outputs to FASFL Y. No imputation applies. Stop for missing required values, nonpositive follow-up or duplicate keys. The documented disagreement between nodes and node4 remains unresolved. Neither variable enters the analysis.

### 4. Primary analysis

Compute each arm's survival by multiplying conditional survival proportions at distinct death times through the horizon. Include those censored at the same time in the risk set immediately before a death. Assume independent censoring within each group. Report numbers at risk at years zero through five. Use log-log 95% confidence intervals for arm estimates.

For independent arms, add the two Greenwood variance estimates and take the square root to obtain the standard error of the difference. Use the unrounded difference plus or minus 1.96 standard errors, with the exact normal quantile in code. Multiply by 100 for reporting. Assess the null of zero difference using this two-sided 95% interval. If either risk set is empty at five years, stop and flag the endpoint as unsupported.

### 5. Supporting analyses and diagnostic rules

Use the ordinary log-rank test with one degree of freedom over all follow-up. Fit a treatment-only Cox model and a model including age in years as a linear term and sex as a binary term. Use observation and female as references, Efron handling of ties, and exponentiated Wald intervals. These models summarize the instantaneous hazard among survivors.

Use scaled Schoenfeld residual tests with the Kaplan–Meier time transformation for each term and globally. If the treatment test suggests nonproportionality, qualify the single hazard ratio and emphasize the fixed-horizon contrast. A large p-value cannot establish proportionality. The log-rank and Cox results are supporting evidence. No familywise error claim applies across outputs.

### 6. Reporting and validation

| Output | Content and population |
|---|---|
| 14.1.1–14.1.2 | All-arm accounting, then comparison-arm baseline means, sample SD and counts |
| 14.2.1–14.2.3 | Deaths, censoring, arm survival and confidence limits, difference and log-rank test |
| 14.2.4–14.2.6 | Unadjusted and adjusted hazard ratios, proportional hazards tests |
| 14.2.7–14.2.8 | Kaplan–Meier curves and treatment hazard ratios with intervals |
| 16.2.1 | Participant follow-up, event coding and source identifier |

Recalculate survival from risk sets without calling survfit, reconcile death records and censor flags, compare annual counts and key estimates with the prior analysis, and inspect the generated listing. Keep all precision until display. Run the R programs from the study root. Record package versions and automated check results. Document changes to the contrast, horizon or exclusions in a new version before interpreting revised outputs.
