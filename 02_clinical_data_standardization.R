
library(survival)

# Create output folders
dir.create("results/01_raw_data", recursive = TRUE, showWarnings = FALSE)
dir.create("results/02_sdtm", recursive = TRUE, showWarnings = FALSE)
writeLines("*", "results/.gitignore")

# Load source data
raw <- survival::colon
os <- subset(raw, etype == 2)

# Validate source records
source_checks <- c(
  "Source records" =
    nrow(raw) == 1858 &&
    all(table(raw$id, raw$etype) == 1),

  "Demographic consistency" =
    nrow(unique(raw[c("id", "age", "sex", "rx")])) == 929,

  "Valid mortality records" =
    !anyNA(os[c("id", "time", "status", "rx", "age", "sex")]) &&
    all(os$time > 0 & os$status %in% 0:1 & os$sex %in% 0:1)
)

stopifnot(all(source_checks))

# DM: Demographics
dm <- data.frame(
  STUDYID = "ONC01",
  DOMAIN = "DM",
  USUBJID = sprintf("ONC01-%04d", os$id),
  SUBJID = as.character(os$id),
  ARMCD = c("OBS", "LEV", "COMB")[
    match(os$rx, c("Obs", "Lev", "Lev+5FU"))
  ],
  ARM = as.character(os$rx),
  AGE = os$age,
  AGEU = "YEARS",
  SEX = ifelse(os$sex == 1, "M", "F")
)

# DS: Recorded deaths
ds <- data.frame(
  STUDYID = "ONC01",
  DOMAIN = "DS",
  USUBJID = dm$USUBJID[os$status == 1],
  DSSEQ = 1L,
  DSCAT = "DISPOSITION EVENT",
  DSTERM = "DEATH",
  DSDECOD = "DEATH"
)

# Validate datasets
stopifnot(
  !anyDuplicated(dm$USUBJID),
  !anyNA(dm$USUBJID),
  !anyNA(dm$ARMCD),
  !anyDuplicated(ds[c("USUBJID", "DSSEQ")])
)

# Export datasets
write.csv(raw, "results/01_raw_data/colon.csv",
          row.names = FALSE, na = "")

write.csv(dm, "results/02_sdtm/DM.csv", row.names = FALSE)
write.csv(ds, "results/02_sdtm/DS.csv", row.names = FALSE)

print(table(dm$ARM))
cat("SDTM completed.\n")
