/*-----------------------------------------------------------------------------
 | Program : customer_attrition_extract.sas
 | Purpose : Monthly customer attrition extract for the retention model.
 |           Joins the SCD2 customer dimension (current rows) to account
 |           closures in the last month. Legacy - predates the EDW mart layer
 |           and reads the dimensions directly.
 | Schedule: Ad hoc, run by CVM analytics on request.
 | Owner   : Finance Analytics (inherited from CVM 2017)
 *----------------------------------------------------------------------------*/

%include "/opt/edw/repo/sas/macros/edw_lib.sas";
%edw_connect(env=%scan(&sysparm,1));
%edw_business_date;

libname CVMOUT "/data/cvm/extracts";

proc sql;
  create table CVMOUT.attrition_&bus_dt_fmt as
  select c.CUST_ID,
         c.SEGMENT_CD,
         c.RISK_RATING_CD,
         c.BRANCH_ID,
         a.ACCT_ID,
         a.PRODUCT_CD,
         a.OPEN_DT,
         a.CLOSE_DT,
         intck('month', a.OPEN_DT, a.CLOSE_DT) as tenure_months
  from EDW.DIM_CUSTOMER c
  inner join EDW.DIM_ACCOUNT a
    on a.CUST_ID = c.CUST_ID
  where c.CURRENT_FLG = 'Y'
    and a.STATUS_CD = 'CLSD'
    and a.CLOSE_DT >= "&month_start"d;
quit;

%edw_row_check(table=CVMOUT.attrition_&bus_dt_fmt, minrows=1);

proc freq data=CVMOUT.attrition_&bus_dt_fmt;
  tables SEGMENT_CD * PRODUCT_CD / nocol nopercent;
  title "Account closures by segment and product - month to &bus_dt";
run;
