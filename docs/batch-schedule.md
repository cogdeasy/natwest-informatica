# EDW nightly batch schedule

Ordered by Control-M folder `EDW_NIGHTLY_BATCH` (see
`scheduling/controlm_edw_nightly.xml`). Times are indicative PROD start times;
the real ordering is condition-driven.

| Time | Job | Workflow | Notes |
|---|---|---|---|
| 01:45 | EDW-STG-LAND-CHECK | — | Gate: all staging feeds COMPLETE; opens BATCH_ID |
| 02:15 | EDW-CUST-CUSTOMER-SCD | wf_CUST_CUSTOMER_SCD_DLY | SCD2 |
| 02:25 | EDW-CUST-CUST-ADDR-SCD | wf_CUST_CUST_ADDR_SCD_DLY | SCD2 |
| 02:35 | EDW-CUST-ACCOUNT-DIM | wf_CUST_ACCOUNT_DIM_DLY | **Blocks all fact loads** |
| 02:35 | EDW-CUST-REFDATA | wf_CUST_REFDATA_DLY | Product + branch dims |
| 03:00 | EDW-TXN-POSTING / CARD / ATM / CHQ | wf_TXN_*_DLY | Templated fact loads |
| 03:10 | EDW-TXN-STANDING-ORDER | wf_TXN_STANDING_ORDER_DLY | |
| 03:30 | EDW-PAY-BACS / CHAPS / FPS / SEPA | wf_PAY_*_DLY | Templated fact loads |
| 04:00 | EDW-PAY-INTL-SWIFT | wf_PAY_INTL_SWIFT_FILE_DLY | MFT file by 03:45; SLA 05:00 |
| 04:00 | EDW-FIN-GL-POSTING | wf_FIN_GL_POSTING_DLY | |
| 04:15 | EDW-PAY-REJECT-REPROC | wf_PAY_REJECT_REPROC_DLY | After all scheme loads |
| 04:30 | EDW-TXN-GL-RECON | wf_TXN_GL_RECON_DLY | Long runner (~55 min) |
| 05:15 | EDW-RISK-LIQUIDITY-AGG | wf_RISK_LIQUIDITY_AGG_DLY | **Hard SLA 06:30** |
| 05:30 | EDW-SAS-DQ-CHECKS | — | SAS DQ gate on FCT_TXN_POSTING |

## Monthly (business day 1, calendar EDW_BD1)

| Job | Workflow / program |
|---|---|
| EDW-FIN-GL-BALANCE-MTH | wf_FIN_GL_BALANCE_MTH |
| EDW-REG-PRA110-EXTRACT | wf_REG_PRA110_EXTRACT_MTH |
| EDW-SAS-FIN-MONTHLY | sas/fin_monthly_summary.sas |

`wf_FIN_GL_BALANCE_MTH_LEGACY` is deprecated (CHG0048112, 2022-11) and not
scheduled; it is retained in the FIN_RISK folder for audit until 2029-11.

## Reruns

Rerun the failed Control-M job after fixing the cause; `.par` regeneration is
automatic. Fact loads are insert-only for the business date — Batch Support
must delete the business date's rows before rerunning a partially loaded fact
(runbook KB0031244).
