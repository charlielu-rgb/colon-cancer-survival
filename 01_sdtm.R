# Load the source dataset, validate keys and build the SDTM-style domains.
library(survival)
study <- "ONC01"
title <- "Overall survival in stage C colon cancer"
nt <- 8
raw <- survival::colon
csv(raw,"01_raw_data/colon.csv")
verify("One recurrence and one mortality row per participant",all(table(raw$id,raw$etype)==1) && nrow(raw)==1858)
verify("Demographics and arm agree across endpoints",nrow(unique(raw[c("id","age","sex","rx")]))==929)
os <- subset(raw,etype==2)
verify("Mortality records have complete valid fields",!anyNA(os[c("id","time","status","rx","age","sex")]) &&
  all(os$time>0 & os$status %in% 0:1 & os$sex %in% 0:1))

# DS contains only supported death events. A censor does not imply completion.
id <- sprintf("ONC01-%04d",os$id)
arm <- c(Obs="OBS",Lev="LEV","Lev+5FU"="COMB")[as.character(os$rx)]
dm <- save_set(data.frame(STUDYID=study,DOMAIN="DM",USUBJID=id,SUBJID=as.character(os$id),
  ARMCD=unname(arm),ARM=as.character(os$rx),AGE=os$age,AGEU="YEARS",SEX=ifelse(os$sex==1,"M","F")),
  "DM","USUBJID",c(STUDYID="Local project code ONC01",DOMAIN="DM",USUBJID="ONC01 plus padded id",
  SUBJID="colon.id",ARMCD="rx Obs/Lev/Lev+5FU to OBS/LEV/COMB",ARM="colon.rx",AGE="colon.age",
  AGEU="Years per source documentation",SEX="colon.sex 1=M, 0=F"))
ds <- save_set(data.frame(STUDYID=study,DOMAIN="DS",USUBJID=id[os$status==1],DSSEQ=1L,
  DSCAT="DISPOSITION EVENT",DSTERM="DEATH",DSDECOD="DEATH"),"DS",c("USUBJID","DSSEQ"),
  c(STUDYID="DM.STUDYID",DOMAIN="DS",USUBJID="DM.USUBJID where etype=2 and status=1",
  DSSEQ="One death per participant",DSCAT="Disposition event",DSTERM="Derived from mortality status 1",
  DSDECOD="Death only. No other disposition inferred"))
