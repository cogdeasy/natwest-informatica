/*-----------------------------------------------------------------------------
 | Program : liquidity_trend_report.sas
 | Purpose : Weekly liquidity flow trend report for Treasury from
 |           EDW.AGG_LIQUIDITY_DLY (loaded by wf_RISK_LIQUIDITY_AGG_DLY).
 |           Produces a 13-week trend by product family and currency.
 | Schedule: Run manually by Treasury MI each Monday (not on Control-M).
 | Owner   : Finance Analytics
 *----------------------------------------------------------------------------*/

%include "/opt/edw/repo/sas/macros/edw_lib.sas";
%edw_connect(env=%scan(&sysparm,1));
%edw_business_date;

proc sql;
  create table work.liq_13wk as
  select BUSINESS_DT,
         PRODUCT_FAMILY_CD,
         CCY_CD,
         INFLOW_AMT,
         OUTFLOW_AMT,
         NET_FLOW_AMT,
         EOD_BALANCE_AMT
  from EDW.AGG_LIQUIDITY_DLY
  where BUSINESS_DT >= "&bus_dt"d - 91;
quit;

%edw_row_check(table=work.liq_13wk, minrows=500);

proc timeseries data=work.liq_13wk out=work.liq_weekly;
  by PRODUCT_FAMILY_CD CCY_CD;
  id BUSINESS_DT interval=week accumulate=total;
  var NET_FLOW_AMT INFLOW_AMT OUTFLOW_AMT;
run;

ods excel file="/data/treasury/mi/liquidity_trend_&bus_dt_fmt..xlsx";
proc report data=work.liq_weekly;
  column PRODUCT_FAMILY_CD CCY_CD BUSINESS_DT NET_FLOW_AMT INFLOW_AMT OUTFLOW_AMT;
  define PRODUCT_FAMILY_CD / group "Product family";
  define CCY_CD / group "Ccy";
run;
ods excel close;
