/*-----------------------------------------------------------------------------
 | Program : dq_fct_txn_checks.sas
 | Purpose : Daily data-quality checks on EDW.FCT_TXN_POSTING after the
 |           PowerCenter load (wf_TXN_POSTING_DLY). Checks:
 |             1. row count vs 20-day trimmed average (+/- 30%)
 |             2. unmatched account surrogate keys (ACCT_SK = -1 convention)
 |             3. GBP conversion sanity (GBP_AMT null where CCY_CD ne GBP)
 |           Failures write to the DQ exceptions dataset and abend the job so
 |           Control-M pages EDW Batch Support.
 | Schedule: Control-M job EDW-SAS-DQ-CHECKS (daily)
 | Owner   : Finance Analytics (tactical - see docs/naming-conventions.md)
 *----------------------------------------------------------------------------*/

%include "/opt/edw/repo/sas/macros/edw_lib.sas";
%edw_connect(env=%scan(&sysparm,1));
%edw_business_date;

libname DQOUT "/data/finance/dq";

proc sql;
  /* 1. volume check */
  create table work.vol_today as
  select count(*) as n_today
  from EDW.FCT_TXN_POSTING
  where POSTING_DT = "&bus_dt"d;

  create table work.vol_hist as
  select POSTING_DT, count(*) as n
  from EDW.FCT_TXN_POSTING
  where POSTING_DT between "&bus_dt"d - 20 and "&bus_dt"d - 1
  group by POSTING_DT;
quit;

proc means data=work.vol_hist noprint;
  var n;
  output out=work.vol_avg mean=avg_n;
run;

data work.dq_volume;
  merge work.vol_today work.vol_avg;
  length check_nm $32 status $4;
  check_nm = 'FCT_TXN_POSTING_VOLUME';
  ratio = n_today / avg_n;
  if 0.7 <= ratio <= 1.3 then status = 'PASS';
  else status = 'FAIL';
run;

proc sql;
  /* 2. unmatched surrogate keys */
  create table work.dq_orphan as
  select 'FCT_TXN_POSTING_ORPHAN_SK' as check_nm length=32,
         count(*) as n_today,
         . as avg_n, . as ratio,
         case when count(*) = 0 then 'PASS' else 'FAIL' end as status length=4
  from EDW.FCT_TXN_POSTING
  where POSTING_DT = "&bus_dt"d and ACCT_SK = -1;

  /* 3. GBP conversion sanity */
  create table work.dq_gbp as
  select 'FCT_TXN_POSTING_GBP_NULL' as check_nm length=32,
         count(*) as n_today,
         . as avg_n, . as ratio,
         case when count(*) = 0 then 'PASS' else 'FAIL' end as status length=4
  from EDW.FCT_TXN_POSTING
  where POSTING_DT = "&bus_dt"d and GBP_AMT is null;
quit;

data DQOUT.dq_fct_txn_&bus_dt_fmt;
  set work.dq_volume work.dq_orphan work.dq_gbp;
  run_dt = datetime();
  format run_dt datetime19.;
run;

proc sql noprint;
  select count(*) into :n_fail
  from DQOUT.dq_fct_txn_&bus_dt_fmt
  where status = 'FAIL';
quit;

%macro dq_gate;
  %if &n_fail > 0 %then %do;
    %put ERROR: &n_fail DQ check(s) failed for &bus_dt - abending for on-call;
    %abort abend;
  %end;
%mend dq_gate;
%dq_gate;
