# Five-year absolute difference and supporting full follow-up models.
arms <- c("Obs","Lev+5FU")
a <- subset(adtte,FASFL=="Y")
idx <- match(a$USUBJID,adsl$USUBJID)
a <- transform(a,rx=factor(TRT01P,levels=arms),time=AVAL,status=1-CNSR,
               age=adsl$AGE[idx],sex=as.integer(adsl$SEX[idx]=="M"))
groups <- split(a,a$rx)
year <- 365.25
km <- survfit(Surv(time,status)~rx,data=a,conf.type="log-log")
s <- summary(km,times=5*year)
delta <- diff(s$surv)
ci <- delta + c(-1,1)*qnorm(.975)*sqrt(sum(s$std.err^2))
fit <- coxph(Surv(time,status)~rx,data=a)
adj <- coxph(Surv(time,status)~rx+age+sex,data=a)
lr <- survdiff(Surv(time,status)~rx,data=a)
cox_table <- function(m) {
  z <- summary(m)
  data.frame(Term=c("Combination vs observation","Age per year","Male vs female")[seq_along(coef(m))],
             HR=z$conf.int[,1],Lower=z$conf.int[,3],Upper=z$conf.int[,4],P=z$coefficients[,5])
}
diagnostic <- function(m,nm) {
  v <- cox.zph(m)$table
  data.frame(Model=nm,Term=rownames(v),ChiSquare=v[,1],DF=v[,2],P=v[,3])
}
