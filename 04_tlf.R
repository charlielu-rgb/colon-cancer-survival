# Build the numbered tables, listings and figures and a portable HTML report.
# R-only embedded PNG encoding keeps the HTML portable.
b64 <- function(path) {
  v <- as.integer(readBin(path,"raw",n=file.size(path)))
  pad <- (-length(v)) %% 3
  m <- matrix(c(v,rep(0,pad)),nrow=3)
  z <- m[1,]*65536 + m[2,]*256 + m[3,]
  i <- as.vector(rbind(z%/%262144,z%/%4096%%64,z%/%64%%64,z%%64))
  letters64 <- c(LETTERS,letters,0:9,"+","/")
  a <- letters64[i+1]
  if(pad) a[length(a)-seq_len(pad)+1] <- "="
  paste(a,collapse="")
}
esc <- function(x) gsub(">","&gt;",gsub("<","&lt;",gsub("&","&amp;",as.character(x),fixed=TRUE),fixed=TRUE),fixed=TRUE)
fmt <- function(x) if(is.numeric(x)) {
  ifelse(is.na(x),"",ifelse(x==round(x),formatC(x,digits=0,format="f"),
    ifelse(abs(x)<0.0001,"<0.0001",formatC(x,digits=4,format="f"))))
} else esc(x)
registry <- list()
emit <- function(id,title,x,note,source) {
  fig <- is.character(x)
  kind <- if(fig) "Figure" else if(startsWith(id,"16")) "Listing" else "Table"
  file <- if(fig) x else paste0(id,".csv")
  if(fig) {
    body <- paste0('<img alt="',title,'" src="data:image/png;base64,',b64(file.path("06_tlf",x)),'">')
  } else {
    csv(x,file.path("06_tlf",file))
    headers <- paste0("<th>",esc(names(x)),"</th>",collapse="")
    vals <- lapply(x,function(v) if(is.numeric(v)) esc(fmt(v)) else esc(v))
    rows <- do.call(paste0,lapply(vals,function(v) paste0("<td>",v,"</td>")))
    body <- paste0("<table><thead><tr>",headers,"</tr></thead><tbody>",
      paste0("<tr>",rows,"</tr>",collapse=""),"</tbody></table>")
  }
  registry[[id]] <<- list(info=data.frame(id,kind,title,file,source,note),
    html=paste0('<section id="r',id,'"><small>',study,' &nbsp; / &nbsp; ',kind,' ',id,
      ' &nbsp; / &nbsp; Retrospective demonstration</small><h2>',title,'</h2><p>',esc(note),
      '</p>',body,'<footer>Source: ',esc(source),' &nbsp; · &nbsp; <a href="#index">Contents</a></footer></section>'))
}
finish <- function() {
  idx <- do.call(rbind,lapply(registry,"[[","info"))
  verify("All planned outputs present and numbered in sequence",
         identical(idx$id,c("14.1.1","14.1.2",paste0("14.2.",seq_len(nt)), "16.2.1")))
  verify("Every registered output exists",file.exists(file.path("06_tlf",idx$file)))
  csv(idx,"08_metadata/output-index.csv")
  csv(do.call(rbind,spec),"08_metadata/variables.csv")
  csv(data.frame(check=qc,result="PASS"),"07_qc/checks.csv")
  capture.output(sessionInfo(),file="07_qc/session.txt")
  style <- 'body{margin:0;background:#edf2f5;color:#163449;font:16px/1.5 Arial,sans-serif}
  section{max-width:1100px;margin:24px auto;padding:36px;background:white;overflow:auto}
  h1,h2{line-height:1.15} small,a{color:#006c64} small{font-weight:bold;letter-spacing:1px}
  table{width:100%;border-collapse:collapse;font-variant-numeric:tabular-nums;font-size:14px}
  th,td{text-align:right;padding:9px;border-bottom:1px solid #dce7ea}th:first-child,td:first-child{text-align:left}
  th{background:#13334c;color:white} tr:nth-child(even){background:#eef7f6}
  img{width:100%;max-height:68vh;object-fit:contain}footer{color:#4f6373;margin-top:20px;font-size:13px}
  @page{size:A4 landscape;margin:14mm}
  @media print{body{background:white}section{margin:0;padding:0;overflow:visible;break-before:page}section:first-of-type{break-before:auto}
  table{font-size:10pt}th,td{padding:4px}tr{break-inside:avoid}th{color:#123;border-bottom:2px solid}img{max-height:135mm}footer a{display:none}}'
  writeLines(enc2utf8(c(paste0('<!doctype html><html lang="en"><meta charset="utf-8"><title>',title,
    '</title><style>',style,'</style><body><section id="index"><small>',study,
    ' &nbsp; / &nbsp; EFFICACY REPORT &nbsp; / &nbsp; v1.0</small><h1>',title,'</h1><p>',finding,
    '</p><p>Educational analysis. Numbers below identify project outputs. CSV files retain full precision.</p>'),
    paste0('<div><a href="#r',idx$id,'">',idx$kind,' ',idx$id,' &nbsp; ',idx$title,'</a></div>'),
    '</section>',vapply(registry,"[[","","html"),'</body></html>')),"06_tlf/report.html",useBytes=TRUE)
  message(study,": ",length(qc)," QC checks passed. Open 06_tlf/report.html")
}

# Figure and risk table share the same time axis.
ticks <- 0:5
risk <- t(vapply(groups, function(g) {
  vapply(ticks, function(t) sum(g$time >= year*t), integer(1))
}, integer(6)))
stopifnot(all(risk[,6] == s$n.risk))
ink <- "#173250"
cols <- c("#A34724","#007568")
png("06_tlf/14.2.7.png", width = 1600, height = 1080, res = 170)
par(mar = c(1, 1, 1, 1), fg = ink, col = ink, family = "sans",
    xaxs = "i", yaxs = "i", xpd = NA)
plot.new()
plot.window(c(-1.1,6.15), c(-.49,1.33))
label <- function(x,y,txt,...) text(x,y,txt,adj = c(0,.5),...)
label(-.96,1.22,"Overall survival through five years",font = 2,cex = 1.45)
label(-.96,1.095,"Stage C colon cancer   /   619 participants   /   Kaplan-Meier estimates",cex = .9)
for (p in (0:4)/4) {
  segments(0,p,5,p,col = "#DCE5EB")
  text(-.1,p,paste0(100*p,"%"),adj = c(1,.5),cex = .83)
}
for (i in 1:2) {
  g <- groups[[i]]
  k <- survfit(Surv(time,status) ~ 1, data = g)
  keep <- k$time <= 5*year
  lines(c(0,k$time[keep]/year,5),c(1,k$surv[keep],s$surv[i]),
        type = "s",col = cols[i],lwd = 2.8,lty = c(2,1)[i])
  points(5,s$surv[i],pch = 16,col = cols[i])
  label(5.09,s$surv[i],sprintf("%.1f%%",100*s$surv[i]),col = cols[i],font = 2)
  y <- -.26 - .11*(i-1)
  label(-.95,y,c("Obs.","Combo")[i],font = 2,col = cols[i],cex = .85)
  text(ticks,y,risk[i,],cex = .85)
}
legend(.15,.39,c("Levamisole + 5-FU","Observation"),col = rev(cols),
       lty = 1:2,lwd = 2.8,bty = "n",cex = .88,text.col = ink)
text(ticks,-.063,ticks,cex = .85)
label(5.19,-.063,"Years",cex = .85)
label(-.95,-.156,"Number at risk",font = 2,cex = .88)
dev.off()
finding <- sprintf("Five-year survival was %.1f%% with combination therapy and %.1f%% with observation. The difference was %.1f percentage points (95%% CI %.1f to %.1f). The historical comparison does not establish benefit against contemporary therapy.",100*s$surv[2],100*s$surv[1],100*delta,100*ci[1],100*ci[2])
emit("14.1.1","Participant accounting",as.data.frame(table(Arm=adsl$TRT01P,Included=adsl$FASFL)) |>
     subset(Freq>0),"All 929 participants. The two-arm efficacy population excludes levamisole alone.","ADSL")
byarm <- function(f) unname(vapply(groups,f,numeric(1)))
emit("14.1.2","Baseline characteristics",data.frame(Arm=arms,N=byarm(nrow),
  MeanAge=byarm(function(g) mean(g$age)),SD=byarm(function(g) sd(g$age)),
  Male=byarm(function(g) sum(g$sex)),Female=byarm(function(g) sum(1-g$sex))),
  "Efficacy population. Age in years. Sex columns show counts.","ADSL")
emit("14.2.1","Overall survival follow-up",data.frame(Arm=arms,N=byarm(nrow),
  Deaths=byarm(function(g) sum(g$status)),Censored=byarm(function(g) sum(g$CNSR)),
  MaxDays=byarm(function(g) max(g$time))),"All available follow-up. Censoring is not a death.","ADTTE")
emit("14.2.2","Five-year survival",data.frame(Measure=c(arms,"Combination minus observation"),AtRisk=c(s$n.risk,NA),Unit=c("%","%","percentage points"),Estimate=100*c(s$surv,delta),
  Lower=100*c(s$lower,ci[1]),Upper=100*c(s$upper,ci[2])),paste(finding,"Arm limits use log-log intervals. The difference uses independent Greenwood variances."),"ADTTE")
emit("14.2.3","Log-rank test",data.frame(ChiSquare=lr$chisq,DF=1,P=pchisq(lr$chisq,1,lower.tail=FALSE)),
     "Two-sided comparison across all follow-up.","ADTTE")
emit("14.2.4","Unadjusted Cox regression",cox_table(fit),"Hazard ratios with 95% Wald limits. Observation is the reference.","ADTTE")
emit("14.2.5","Adjusted Cox regression",cox_table(adj),"All follow-up. Hazard ratios with 95% Wald limits.","ADSL and ADTTE")
emit("14.2.6","Proportional hazards diagnostics",rbind(diagnostic(fit,"Crude"),diagnostic(adj,"Adjusted")),
     "Scaled Schoenfeld residual tests. Large p-values do not establish proportionality.","ADSL and ADTTE")
emit("14.2.7","Kaplan–Meier survival estimates","14.2.7.png","The figure stops at five years. Combo denotes levamisole plus fluorouracil.","ADTTE")
z <- rbind(cox_table(fit),cox_table(adj)[1,])
png("06_tlf/14.2.8.png",width=1500,height=640,res=160)
par(mar=c(4.5,9,2,2),col.axis="#163449",las=1)
plot(z$HR,2:1,log="x",xlim=c(.45,1.15),ylim=c(.45,2.55),axes=FALSE,type="n",xlab="Hazard ratio (log scale)",ylab="")
axis(1,at=c(.5,.6,.7,.8,.9,1,1.1))
axis(2,at=1:2,labels=c("Adjusted","Unadjusted"),tick=FALSE)
abline(v=1,lty=2,col="gray40")
segments(z$Lower,2:1,z$Upper,2:1,lwd=3,col="#007569")
points(z$HR,2:1,pch=16,cex=1.4,col="#12334A")
text(z$HR,2:1+.26,sprintf("%.3f (%.3f to %.3f)",z$HR,z$Lower,z$Upper),cex=.86)
dev.off()
emit("14.2.8","Treatment hazard ratios","14.2.8.png","Combination versus observation, 95% confidence intervals. Both models use the same participants. Adjustment includes age and sex.","ADTTE and ADSL")
emit("16.2.1","Participant survival records",a[c("USUBJID","TRT01P","AVAL","CNSR","EVNTDESC","SRCID")],
  "Two-arm efficacy population. AVAL is follow-up in days. CNSR equals 0 for death and 1 for censoring. SRCID locates the source mortality row with etype 2.","ADTTE")
