# Create output folders
dir.create("results/03_adam", recursive = TRUE, showWarnings = FALSE)
dir.create("results/08_metadata", recursive = TRUE, showWarnings = FALSE)

# ADSL: Subject-level analysis dataset
adsl <- dm[c("STUDYID", "USUBJID", "AGE", "SEX")]

adsl$TRT01P <- dm$ARM
adsl$TRT01PN <- match(dm$ARMCD, c("OBS", "COMB", "LEV"))
adsl$FASFL <- ifelse(dm$ARMCD == "LEV", "N", "Y")

# Match source mortality records
i <- match(as.integer(dm$SUBJID), os$id)

# ADTTE: Time-to-event analysis dataset
adtte <- adsl[c("STUDYID", "USUBJID", "TRT01P",
                "TRT01PN", "FASFL")]

adtte$PARAMCD <- "OS"
adtte$PARAM <- "Overall survival (days)"
adtte$AVAL <- os$time[i]
adtte$CNSR <- 1L - os$status[i]

adtte$EVNTDESC <- ifelse(
  adsl$USUBJID %in% ds$USUBJID,
  "Death", "Censored"
)

adtte$SRCID <- os$id[i]
adtte$SRCTYPE <- 2

# Validate datasets
stopifnot(
  nrow(adsl) == 929,
  nrow(adtte) == 929,
  !anyNA(adtte),
  !anyDuplicated(adsl$USUBJID),
  !anyDuplicated(adtte[c("USUBJID", "PARAMCD")]),
  sum(adsl$FASFL == "Y") == 619,
  all(adtte$CNSR %in% 0:1)
)

# Export datasets
write.csv(adsl, "results/03_adam/ADSL.csv", row.names = FALSE)
write.csv(adtte, "results/03_adam/ADTTE.csv", row.names = FALSE)

# Key variable mappings
variables <- data.frame(
  Variable = c("TRT01P", "TRT01PN", "FASFL",
               "AVAL", "CNSR", "SRCID"),
  Source = c("DM.ARM", "DM.ARMCD", "DM.ARMCD",
             "colon.time", "1 - colon.status", "colon.id")
)

write.csv(variables, "results/08_metadata/variables.csv",
          row.names = FALSE)

print(table(adsl$TRT01P, adsl$FASFL))
cat("ADaM completed.\n")
