
# Create output folder
dir.create("results/03_adam", recursive = TRUE, showWarnings = FALSE)

# ADSL: Subject-level analysis dataset
adsl <- data.frame(
  dm[c("STUDYID", "USUBJID", "AGE", "SEX")],
  TRT01P = dm$ARM,
  TRT01PN = match(dm$ARMCD, c("OBS", "COMB", "LEV")),
  FASFL = ifelse(dm$ARMCD != "LEV", "Y", "N")
)

# Match mortality records
j <- match(as.integer(dm$SUBJID), os$id)

# ADTTE: Time-to-event analysis dataset
adtte <- data.frame(
  adsl[c("STUDYID", "USUBJID", "TRT01P", "TRT01PN", "FASFL")],
  PARAMCD = "OS",
  PARAM = "Overall survival (days)",
  AVAL = os$time[j],
  CNSR = 1L - os$status[j],
  EVNTDESC = ifelse(adsl$USUBJID %in% ds$USUBJID, "Death", "Censored"),
  SRCID = os$id[j],
  SRCTYPE = 2
)

# Validate datasets
stopifnot(
  nrow(adsl) == 929,
  nrow(adtte) == 929,
  !anyDuplicated(adsl$USUBJID),
  !anyNA(adtte$AVAL),
  sum(adsl$FASFL == "Y") == 619,
  all(adtte$CNSR %in% 0:1)
)

# Export datasets
write.csv(adsl, "results/03_adam/ADSL.csv", row.names = FALSE)
write.csv(adtte, "results/03_adam/ADTTE.csv", row.names = FALSE)

# Check results
table(adsl$TRT01P, adsl$FASFL)
table(adtte$CNSR)
