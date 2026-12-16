# Oncology Clinical Trial: Colon Cancer Survival Analysis

**R | Clinical Biostatistics | Survival Analysis | SDTM | ADaM | SAP | TLF | QC**

## Project Overview

An end-to-end clinical statistical programming project evaluating overall survival in patients with stage C colon cancer receiving levamisole plus fluorouracil versus observation.

The project uses historical randomized clinical trial data from [survival::colon](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/colon.html), including 619 participants across the two selected treatment groups.

## Key Findings

| Outcome | Observation | Combination |
|---|---:|---:|
| Participants | 315 | 304 |
| Deaths | 168 | 123 |
| Five-year survival | 52.6% | 63.4% |

- **Absolute survival improvement:** 10.8 percentage points (95% CI: 3.1–18.6).
- **Hazard ratio:** 0.689 (95% CI: 0.546–0.869).
- **Relative mortality hazard reduction:** 31.1%.

## Statistical Methods

- Kaplan–Meier survival estimation.
- Log-rank hypothesis testing.
- Unadjusted and adjusted Cox regression.
- Proportional hazards assumption assessment.
- Treatment effect and confidence interval estimation.

## Programming Workflow

```mermaid
flowchart TD
    A["Clinical Trial Data"] --> B["SDTM: DM and DS"]
    B --> C["ADaM: ADSL and ADTTE"]
    C --> D["Survival Analysis"]
    D --> E["Tables, Listings and Figures"]
    E --> F["Quality Control"]
    F --> G["Validated Statistical Outputs"]
```

## Repository Structure

| File | Purpose |
|---|---|
| [SAP.md](SAP.md) | Statistical analysis plan |
| [01_sdtm.R](01_sdtm.R) | Clinical data standardization |
| [02_adam.R](02_adam.R) | Analysis dataset development |
| [03_survival_analysis.R](03_survival_analysis.R) | Statistical modeling |
| [04_tlf.R](04_tlf.R) | Clinical statistical reporting |
| [05_quality_control.R](05_quality_control.R) | Automated validation |
| [run_all.R](run_all.R) | Master execution program |

## Technical Deliverables

- 2 SDTM-style domains: DM and DS.
- 2 ADaM-style datasets: ADSL and ADTTE.
- 11 numbered statistical outputs.
- Automated quality control checks.
- Retrospective statistical analysis plan.
- Reproducible HTML statistical report.

## Reproducibility

Tested with R 4.5.0 and survival 3.8-3.

```r
if (!requireNamespace("survival", quietly = TRUE))
    install.packages("survival")

source("run_all.R")
```

The master program executes all numbered scripts sequentially.

**Statistical report:** `results/06_tlf/report.html`

**Quality control:** `results/07_qc/checks.csv`

## Project Scope

An educational clinical biostatistics project implementing selected CDISC conventions. The SAP is retrospective, and automated quality control does not replace independent programming validation. Generated participant-level records remain local.
