
# Oncology Clinical Trial: Overall Survival

**R | Clinical Biostatistics | Survival Analysis | SDTM | ADaM | SAP | TLF | QC**

## Project Overview

A retrospective clinical trial analysis comparing overall survival between levamisole plus fluorouracil and observation in patients with stage C colon cancer.

Data source: [survival::colon](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/colon.html).

## Key Findings

| Outcome | Observation | Combination |
|---|---:|---:|
| Participants | 315 | 304 |
| Deaths | 168 | 123 |
| Five-year survival | 52.6% | 63.4% |

- Absolute survival difference: 10.8 percentage points (95% CI: 3.1–18.6).
- Unadjusted hazard ratio: 0.689 (95% CI: 0.546–0.869).
- Adjusted hazard ratio: 0.687.

## Statistical Methods

- Kaplan–Meier survival estimation.
- Log-rank test.
- Unadjusted and adjusted Cox regression.
- Proportional hazards diagnostics.

## Analysis Workflow

```mermaid
flowchart TD
    A[Clinical Trial Data] --> B[02 Clinical Data Standardization]
    B --> C[03 Analysis Dataset Construction]
    C --> D[04 Survival Analysis]
    D --> E[05 Tables Listings Figures]
    E --> F[06 Quality Control]
    F --> G[Final Statistical Report]
    H[01 Statistical Analysis Plan] -.-> D
    I[07 Run Analysis] -.-> B
```

## Repository Structure

| File | Purpose |
|---|---|
| [01_statistical_analysis_plan.md](01_statistical_analysis_plan.md) | Statistical analysis plan |
| [02_clinical_data_standardization.R](02_clinical_data_standardization.R) | SDTM-style DM and DS |
| [03_analysis_dataset_construction.R](03_analysis_dataset_construction.R) | ADaM-style ADSL and ADTTE |
| [04_survival_analysis.R](04_survival_analysis.R) | Statistical analysis |
| [05_tables_listings_figures.R](05_tables_listings_figures.R) | Statistical reporting |
| [06_quality_control.R](06_quality_control.R) | Automated validation |
| [07_run_analysis.R](07_run_analysis.R) | Execute all programs |

## Reproduce the Analysis

```r
source("07_run_analysis.R")
```

## Deliverables

- Two SDTM-style domains.
- Two ADaM-style datasets.
- Eight statistical tables.
- Two statistical figures.
- One participant listing.
- Sixteen automated quality checks.
- HTML statistical report.

Report: `results/06_tlf/report.html`

QC results: `results/07_qc/checks.csv`

## Scope

Educational implementation of selected CDISC conventions. The SAP is retrospective. Automated checks do not replace independent programming validation. Participant-level outputs remain local.

