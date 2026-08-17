/*-----------------------------------------------------------------------------
 | Program : fin_monthly_summary.sas
 | Purpose : Monthly finance summarisation pack. Rolls up the month-end GL
 |           balance aggregate (EDW.AGG_GL_BALANCE_MTH, loaded by PowerCenter
 |           workflow wf_FIN_GL_BALANCE_MTH) into the management reporting
 |           dataset consumed by the Finance MI Excel pack.
 | Schedule: Control-M job EDW-SAS-FIN-MONTHLY (business day 1)
 | Owner   : Finance Analytics
 *----------------------------------------------------------------------------*/

%include "/opt/edw/repo/sas/macros/edw_lib.sas";
%edw_connect(env=%scan(&sysparm,1));
%edw_business_date;

libname FINOUT "/data/finance/mi/monthly";

/* GL class mapping is maintained by Finance Control in the staging table -
   deliberately re-read each month, do not cache. */
proc sql;
  create table work.gl_bal_class as
  select b.GL_ACCOUNT_CD,
         b.COST_CENTRE_CD,
         b.BALANCE_MONTH,
         b.DR_AMT,
         b.CR_AMT,
         b.NET_AMT,
         b.POSTING_CNT,
         coalesce(g.GL_CLASS_CD, 'UNMAPPED') as GL_CLASS_CD
  from EDW.AGG_GL_BALANCE_MTH b
  left join EDW.V_GL_ACCOUNT g
    on g.GL_ACCOUNT_CD = b.GL_ACCOUNT_CD
  where b.BALANCE_MONTH = "&month_start"d;
quit;

%edw_row_check(table=work.gl_bal_class, minrows=100);

/* Any UNMAPPED class is a Finance Control action - report, do not fail. */
proc sql;
  create table work.unmapped as
  select * from work.gl_bal_class where GL_CLASS_CD = 'UNMAPPED';
quit;

proc summary data=work.gl_bal_class nway;
  class GL_CLASS_CD COST_CENTRE_CD BALANCE_MONTH;
  var DR_AMT CR_AMT NET_AMT POSTING_CNT;
  output out=FINOUT.fin_gl_summary_&bus_dt_fmt (drop=_type_ _freq_) sum=;
run;

proc print data=work.unmapped (obs=50);
  title "UNMAPPED GL accounts - refer to Finance Control";
run;
