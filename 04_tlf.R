# Create output folders
out <- "results/06_tlf"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
dir.create("results/08_metadata", recursive = TRUE, showWarnings = FALSE)

# Calculate statistics by treatment group
byarm <- function(f) unname(sapply(groups, f))

# Table 1: Participant accounting
t1 <- subset(
  as.data.frame(table(Arm = adsl$TRT01P, Included = adsl$FASFL)),
  Freq > 0
)

# Table 2: Baseline characteristics
t2 <- data.frame(
  Arm = arms,
  N = byarm(nrow),
  MeanAge = byarm(function(g) mean(g$age)),
  SD = byarm(function(g) sd(g$age)),
  Male = byarm(function(g) sum(g$sex)),
  Female = byarm(function(g) sum(1 - g$sex))
)

# Table 3: Survival outcomes
t3 <- data.frame(
  Arm = arms,
  N = byarm(nrow),
  Deaths = byarm(function(g) sum(g$status)),
  Censored = byarm(function(g) sum(g$CNSR)),
  MaxDays = byarm(function(g) max(g$time))
)

# Table 4: Five-year survival
t4 <- data.frame(
  Measure = c(arms, "Combination minus observation"),
  AtRisk = c(s$n.risk, NA),
  Unit = c("%", "%", "percentage points"),
  Estimate = 100 * c(s$surv, delta),
  Lower = 100 * c(s$lower, ci[1]),
  Upper = 100 * c(s$upper, ci[2])
)

# Table 5: Log-rank test
t5 <- data.frame(
  ChiSquare = lr$chisq,
  DF = 1,
  P = pchisq(lr$chisq, 1, lower.tail = FALSE)
)

# Tables 6-8: Cox regression and diagnostics
t6 <- cox_table(fit)
t7 <- cox_table(adj)
t8 <- rbind(
  ph_table(fit, "Crude"),
  ph_table(adj, "Adjusted")
)

# Participant listing
listing <- a[c("USUBJID", "TRT01P", "AVAL",
               "CNSR", "EVNTDESC", "SRCID")]

# Export tables and listing
tables <- list(
  "14.1.1" = t1,
  "14.1.2" = t2,
  "14.2.1" = t3,
  "14.2.2" = t4,
  "14.2.3" = t5,
  "14.2.4" = t6,
  "14.2.5" = t7,
  "14.2.6" = t8,
  "16.2.1" = listing
)

for (id in names(tables)) {
  write.csv(tables[[id]],
            file.path(out, paste0(id, ".csv")),
            row.names = FALSE, na = "")
}

# Annual numbers at risk
risk <- rbind(
  sapply(0:5, function(y) sum(groups[[1]]$time >= y * year)),
  sapply(0:5, function(y) sum(groups[[2]]$time >= y * year))
)

# Figure 1: Kaplan-Meier survival curves
png(file.path(out, "14.2.7.png"),
    width = 1000, height = 800, res = 120)

par(mar = c(8, 5, 3, 2))

plot(km, xscale = year, xlim = c(0, 5 * year),
     ylim = c(0, 1), col = c("red", "blue"),
     lwd = 2, conf.int = FALSE, mark.time = FALSE,
     xaxt = "n", xlab = "", ylab = "Survival probability",
     main = "Five-year overall survival")

axis(1, at = 0:5 * year, labels = 0:5)
mtext("Years", side = 1, line = 2.5)

legend("bottomleft", legend = arms,
       col = c("red", "blue"), lwd = 2)

mtext("Number at risk: Observation (red), Combination (blue)",
      side = 1, line = 4, cex = 0.8)

mtext(risk[1, ], side = 1, line = 5,
      at = 0:5 * year, col = "red")

mtext(risk[2, ], side = 1, line = 6,
      at = 0:5 * year, col = "blue")

dev.off()

# Figure 2: Hazard ratio forest plot
z <- rbind(t6[1, ], t7[1, ])

png(file.path(out, "14.2.8.png"),
    width = 1000, height = 500, res = 120)

par(mar = c(5, 8, 3, 2))

plot(z$HR, 2:1, pch = 19, yaxt = "n",
     xlim = c(0.45, 1.15), ylim = c(0.5, 2.5),
     log = "x", xlab = "Hazard ratio",
     ylab = "", main = "Treatment hazard ratios")

axis(2, at = 2:1,
     labels = c("Unadjusted", "Adjusted"), las = 1)

segments(z$Lower, 2:1, z$Upper, 2:1, lwd = 2)
abline(v = 1, lty = 2)

dev.off()

# Output index
index <- data.frame(
  id = c("14.1.1", "14.1.2", paste0("14.2.", 1:8), "16.2.1"),
  kind = c(rep("Table", 8), rep("Figure", 2), "Listing"),
  title = c(
    "Participant accounting",
    "Baseline characteristics",
    "Survival outcomes",
    "Five-year survival",
    "Log-rank test",
    "Unadjusted Cox regression",
    "Adjusted Cox regression",
    "Proportional hazards diagnostics",
    "Kaplan-Meier survival curves",
    "Treatment hazard ratios",
    "Participant survival listing"
  ),
  source = c("ADSL", "ADSL", rep("ADTTE", 4),
             "ADSL and ADTTE", "ADSL and ADTTE",
             "ADTTE", "ADSL and ADTTE", "ADTTE"),
  note = c(
    "All treatment groups",
    "Two-arm analysis population",
    "All follow-up",
    "Estimates and 95% confidence intervals",
    "Two-sided test",
    "Observation reference group",
    "Adjusted for age and sex",
    "Schoenfeld residual tests",
    "Annual numbers at risk",
    "95% confidence intervals",
    "Participant-level survival records"
  )
)

index$file <- paste0(
  index$id,
  ifelse(index$kind == "Figure", ".png", ".csv")
)

write.csv(index, "results/08_metadata/output-index.csv",
          row.names = FALSE)

print(index)

