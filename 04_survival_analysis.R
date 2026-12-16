library(survival)

# Select analysis population
a <- subset(adtte, FASFL == "Y")

arms <- c("Obs", "Lev+5FU")

a$rx <- factor(a$TRT01P, levels = arms)
a$time <- a$AVAL
a$status <- 1 - a$CNSR

# Add baseline covariates
i <- match(a$USUBJID, adsl$USUBJID)

a$age <- adsl$AGE[i]
a$sex <- as.integer(adsl$SEX[i] == "M")

groups <- split(a, a$rx)
year <- 365.25

# Kaplan-Meier analysis
km <- survfit(Surv(time, status) ~ rx,
              data = a, conf.type = "log-log")

# Five-year survival difference
s <- summary(km, times = 5 * year)

stopifnot(length(s$surv) == 2, all(s$n.risk > 0))

delta <- s$surv[2] - s$surv[1]
se <- sqrt(sum(s$std.err^2))
ci <- delta + c(-1, 1) * qnorm(0.975) * se

# Log-rank test
lr <- survdiff(Surv(time, status) ~ rx, data = a)

# Cox regression
contrasts(a$rx) <- contr.treatment(2)

fit <- coxph(Surv(time, status) ~ rx,
             data = a, ties = "efron")

adj <- coxph(Surv(time, status) ~ rx + age + sex,
             data = a, ties = "efron")

# Extract Cox regression results
cox_table <- function(model) {
  z <- summary(model)

  data.frame(
    Term = c("Combination vs observation",
             "Age per year",
             "Male vs female")[seq_along(coef(model))],
    HR = z$conf.int[, 1],
    Lower = z$conf.int[, 3],
    Upper = z$conf.int[, 4],
    P = z$coefficients[, 5]
  )
}

# Proportional hazards diagnostics
ph_table <- function(model, label) {
  z <- cox.zph(model)$table

  data.frame(
    Model = label,
    Term = rownames(z),
    ChiSquare = z[, 1],
    DF = z[, 2],
    P = z[, 3]
  )
}

# Display results
print(s)
print(100 * c(Difference = delta, Lower = ci[1], Upper = ci[2]))
print(cox_table(fit))
print(cox_table(adj))

cat("Survival analysis completed.\n")

