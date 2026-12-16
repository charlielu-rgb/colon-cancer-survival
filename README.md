# Five-year survival in stage C colon cancer

**Clinical question.** How did survival differ between levamisole plus fluorouracil and observation in a historical trial?

At five years, estimated survival was **63.4% with combination therapy and 52.6% with observation**. The absolute difference was 10.8 percentage points (95% CI 3.1 to 18.6). Across all follow-up, the unadjusted hazard ratio was 0.689 (95% CI 0.546 to 0.869). The hazard ratio describes relative instantaneous rates among survivors. The five-year difference describes the absolute survival gap.

| Outcome | Observation | Combination |
|---|---:|---:|
| Participants | 315 | 304 |
| Deaths during follow-up | 168 | 123 |
| Five-year survival | 52.6% | 63.4% |
| At risk at year five | 160 | 187 |

## Reproduce

Open this folder in R and run the following. Tested on R 4.5.0 with survival 3.8-3.

```r
if (!requireNamespace("survival", quietly = TRUE)) install.packages("survival")
source("run_all.R")
```

## Data provenance

This historical analysis uses [survival::colon](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/colon.html). The mortality record supplies follow-up time and event status. ADTTE codes death as CNSR 0 and censoring as CNSR 1.

The 929 available participants include 310 receiving levamisole alone. The analysis uses 619 in the two groups relevant to this question. DS contains only the 452 recorded deaths across all arms. No reason for censoring, completion status or calendar date was derived. ADTTE reads elapsed time directly from the source mortality record because calendar dates are unavailable.

## Review the code

The scripts share a single analysis environment. Run the entry point from the repository root. Individual scripts expect objects created in earlier steps.

- [01_sdtm.R](01_sdtm.R) — Load the source dataset, validate keys and build the SDTM-style domains.
- [02_adam.R](02_adam.R) — Derive analysis populations and endpoint records from standardized data.
- [03_survival_analysis.R](03_survival_analysis.R) — Five-year absolute difference and supporting full follow-up models.
- [04_tlf.R](04_tlf.R) — Build the numbered tables, listings and figures and a portable HTML report.
- [05_quality_control.R](05_quality_control.R) — Reconcile analysis records and check numerical benchmarks.
- [run_all.R](run_all.R) — Run all numbered scripts in order.
- [SAP.md](SAP.md) — Retrospective statistical analysis plan.

## Local results

A successful run builds **results/06_tlf/report.html** with all 11 numbered outputs and embedded figures. Open the file in a browser. Check results/07_qc/checks.csv for the automated checks and results/08_metadata for variable mappings and the output index. Rerunning replaces the generated outputs.

The results folder contains participant-level records. Keep it local. The script writes a Git ignore rule inside that folder. Upload only the R and Markdown files when using the GitHub website.

**Scope.** This educational implementation uses selected SDTM and ADaM conventions. The source does not support full regulatory submission validation. The statistical plan documents a retrospective exercise. Automated checks do not constitute separate programmer sign-off.
