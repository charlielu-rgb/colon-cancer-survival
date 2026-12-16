# Install required package if necessary
if (!requireNamespace("survival", quietly = TRUE)) {
  install.packages("survival")
}

# Run statistical programming workflow
source("01_sdtm.R")
source("02_adam.R")
source("03_survival_analysis.R")
source("04_tlf.R")
source("05_quality_control.R")

# Completion message
cat("\nAnalysis completed successfully.\n")
cat("Report: results/06_tlf/report.html\n")
cat("QC results: results/07_qc/checks.csv\n")
