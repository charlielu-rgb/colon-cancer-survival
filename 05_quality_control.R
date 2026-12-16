# Create QC folder
dir.create("results/07_qc", recursive = TRUE, showWarnings = FALSE)

# Independently calculate five-year Kaplan-Meier survival
manual_km <- function(g) {
  events <- unique(g$time[g$status == 1 & g$time <= 5 * year])
  result <- 1

  for (t in events) {
    result <- result *
      (1 - sum(g$time == t & g$status == 1) / sum(g$time >= t))
  }

  result
}

# Name the three source checks
names(source_checks) <- c(
  "Source records",
  "Demographic consistency",
  "Valid mortality records"
)

# Quality control checks
checks <- c(
  source_checks,

  "Participant records" =
    nrow(adsl) == 929 && nrow(adtte) == 929,

  "Censoring consistency" =
    all((adtte$CNSR == 0) == (adtte$USUBJID %in% ds$USUBJID)),

  "Survival time consistency" =
    all(adtte$AVAL == os$time[match(adtte$SRCID, os$id)]),

  "Population sizes" =
    all(t3$N == c(315, 304)),

  "Death counts" =
    all(t3$Deaths == c(168, 123)),

  "Numbers at risk" =
    all(risk == rbind(
      c(315, 291, 239, 205, 177, 160),
      c(304, 279, 244, 226, 205, 187)
    )),

  "Kaplan-Meier validation" =
    all(abs(byarm(manual_km) - s$surv) < 1e-10),

  "Treatment effect validation" =
    all(abs(c(delta, t6$HR[1], t7$HR[1]) -
      c(0.108346157, 0.6887965, 0.6866907)) < 1e-5),

  "Participant listing" =
    nrow(read.csv(file.path(out, "16.2.1.csv"))) == 619,

  "Log-rank validation" =
    abs(lr$chisq - 9.965666) < 1e-5,

  "Valid regression estimates" =
    all(is.finite(c(coef(fit), coef(adj),
                    confint(fit), confint(adj)))),

  "Output numbering" =
    identical(index$id,
      c("14.1.1", "14.1.2", paste0("14.2.", 1:8), "16.2.1")),

  "Output files exist" =
    all(file.exists(file.path(out, index$file)))
)

# Save QC results
qc <- data.frame(
  Check = names(checks),
  Result = ifelse(checks, "PASS", "FAIL")
)

write.csv(qc, "results/07_qc/checks.csv", row.names = FALSE)
capture.output(sessionInfo(), file = "results/07_qc/session.txt")

print(qc)
stopifnot(all(checks))

# Generate HTML report
report <- file.path(out, "report.html")

writeLines(c(
  "<html><body>",
  "<h1>Colon Cancer Survival Analysis</h1>",
  sprintf("<p>Observation: %.1f%% five-year survival</p>", 100*s$surv[1]),
  sprintf("<p>Combination: %.1f%% five-year survival</p>", 100*s$surv[2]),
  sprintf("<p>Survival difference: %.1f percentage points</p>", 100*delta),
  sprintf("<p>Hazard ratio: %.3f</p>", t6$HR[1]),
  sprintf("<p>Quality checks passed: %d/%d</p>", sum(checks), length(checks))
), report)

# Include tables, listings and figures
for (i in seq_len(nrow(index))) {

  cat("<h2>", index$id[i], index$title[i], "</h2>",
      file = report, append = TRUE)

  if (index$kind[i] == "Figure") {

    cat("<img src='", index$file[i], "' width='800'>",
        sep = "", file = report, append = TRUE)

  } else {

    cat("<a href='", index$file[i], "'>View CSV</a>",
        sep = "", file = report, append = TRUE)

    cat("<pre>",
        capture.output(print(tables[[index$id[i]]], row.names = FALSE)),
        "</pre>", sep = "\n", file = report, append = TRUE)
  }
}

cat("</body></html>", file = report, append = TRUE)

message(sum(checks), "/", length(checks), " QC checks passed.")
