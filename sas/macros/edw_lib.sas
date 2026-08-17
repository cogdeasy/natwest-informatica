/*-----------------------------------------------------------------------------
 | Macro library : edw_lib.sas
 | Purpose       : Shared connection + utility macros for legacy Finance
 |                 Analytics SAS batch jobs that read the Teradata EDW.
 | Usage         : %include "/opt/edw/repo/sas/macros/edw_lib.sas";
 | Owner         : Finance Analytics
 | Note          : Credentials come from the SAS metadata authdomain, never
 |                 hard-code passwords in programs (audit finding FA-2019-07).
 *----------------------------------------------------------------------------*/

%macro edw_connect(env=prod);
  %global edw_tdpid;
  %if &env = prod %then %let edw_tdpid = tdedwp;
  %else %if &env = uat %then %let edw_tdpid = tdedwu;
  %else %let edw_tdpid = tdedwd;

  libname EDW teradata server="&edw_tdpid" database=EDW
          authdomain="TeradataAuth" mode=teradata;
%mend edw_connect;

%macro edw_business_date;
  /* Business date = previous working day (simple Mon-Fri rule; bank holidays
     handled upstream by Control-M calendar, this is a fallback only). */
  %global bus_dt bus_dt_fmt month_start;
  data _null_;
    bd = intnx('weekday', today(), -1);
    call symputx('bus_dt', put(bd, date9.));
    call symputx('bus_dt_fmt', put(bd, yymmddn8.));
    call symputx('month_start', put(intnx('month', bd, 0, 'b'), date9.));
  run;
%mend edw_business_date;

%macro edw_row_check(table=, minrows=1);
  /* Abort the job if a load looks short - crude DQ gate used by all jobs. */
  proc sql noprint;
    select count(*) into :_nrows from &table;
  quit;
  %if &_nrows < &minrows %then %do;
    %put ERROR: &table has &_nrows rows (expected >= &minrows) - aborting;
    %abort abend;
  %end;
%mend edw_row_check;
