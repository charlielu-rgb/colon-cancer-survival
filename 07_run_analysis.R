library(survival)

# Remove previous report and QC results
unlink(c("results/06_tlf/report.html",
         "results/07_qc/checks.csv"))

# Execute programs in order
source("02_clinical_data_standardization.R")
source("03_analysis_dataset_construction.R")
source("04_survival_analysis.R")
source("05_tables_listings_figures.R")
source("06_quality_control.R")

cat("Analysis completed successfully.\n")
cat("Report: results/06_tlf/report.html\n")
cat("QC: results/07_qc/checks.csv\n")
