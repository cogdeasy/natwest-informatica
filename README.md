# edw-powercenter — EDW batch repository export

Version-controlled export of the PROD PowerCenter repository (`REP_EDW_PROD`)
for the enterprise data warehouse nightly batch, plus the operational
artefacts needed to run it (parameter files, wrapper scripts, Control-M
definitions, DDL) and the residual legacy SAS finance jobs.

This repo is **read-mostly**: the source of truth for PowerCenter objects is
the repository itself. Exports are refreshed quarterly (or after a production
release) via `scripts/export_repo_objects.ksh` and committed. Do not hand-edit
the XML exports — make changes in Designer/Workflow Manager, release through
change control, then re-export.

## Layout

| Path | Contents |
|---|---|
| `powercenter/SHARED/` | Reusable objects: `mplt_AUDIT_COLS`, `mplt_CCY_CONVERT_GBP`, common lookups |
| `powercenter/CUST_MDM/` | Customer/party mastering — SCD2 dimensions, account/product/branch dims. Oldest folder; some object names predate the current standard |
| `powercenter/TXN_CORE/` | Daily transaction/posting fact loads + GL/subledger reconciliation |
| `powercenter/PAYMENTS/` | Scheme payment feeds (BACS, CHAPS, FPS, SEPA), SWIFT charge file, reject reprocessing |
| `powercenter/FIN_RISK/` | GL posting fact, month-end balance aggregate, liquidity aggregate, PRA110 extract |
| `params/{dev,uat,prod}/` | Workflow parameter files (`.par`). `%%...%%` tokens substituted at run time by `set_batch_params.ksh` |
| `scripts/` | ksh wrappers invoked by Control-M (`pmcmd`/`pmrep`/SAS) |
| `scheduling/` | Control-M deftable export for folder `EDW_NIGHTLY_BATCH` |
| `ddl/` | Oracle staging DDL (`CBS_STG`/`CRD_STG`/`PYH_STG`/`FIN_STG`) and Teradata EDW DDL |
| `sas/` | Legacy Finance Analytics SAS jobs reading the EDW directly |
| `docs/` | Naming conventions, batch schedule |

## Environments and connections

| Env | Integration service | Domain | Source connection | Target connection |
|---|---|---|---|---|
| PROD | `INT_SVC_EDW_PROD` | `DOM_EDW_PROD` | `ORA_STG_PROD` | `TD_EDW_PROD` |
| UAT | `INT_SVC_EDW_UAT` | `DOM_EDW_UAT` | `ORA_STG_UAT` | `TD_EDW_UAT` |
| DEV | `INT_SVC_EDW_DEV` | `DOM_EDW_DEV` | `ORA_STG_DEV` | `TD_EDW_DEV` |

Sessions reference `$DBConnectionSRC`/`$DBConnectionTGT`; the concrete
connection is resolved per environment in the `.par` files.

## Batch overview

The nightly batch is ordered by Control-M (`scheduling/controlm_edw_nightly.xml`).
High level: staging landed check → dimension loads (CUST_MDM) → fact loads
(TXN_CORE, PAYMENTS, FIN_RISK) → reconciliation and aggregates → monthly
regulatory extracts. `wf_CUST_ACCOUNT_DIM_DLY` must complete before any fact
workflow (persistent lookup cache on `DIM_ACCOUNT` — see the note in
`scripts/run_edw_workflow.ksh`). See `docs/batch-schedule.md`.

## Support

- Batch failures: EDW Batch Support (edw-batch-support DL), on-call rota in
  the ops runbook (ServiceNow KB0031244).
- SAS jobs: Finance Analytics.
- Changes require a change record; the FIN_RISK folder additionally requires
  Finance sign-off.
