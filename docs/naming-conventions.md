# Naming conventions (DE-STD-001)

Applies to all new PowerCenter objects since 2019. The CUST_MDM folder
pre-dates the standard and retains legacy names (`M_LOAD_*`); do not rename
legacy objects without a change record — downstream SAS jobs and monitoring
reference session log names.

## Objects

| Prefix | Object | Example |
|---|---|---|
| `m_` | Mapping: `m_<AREA>_<ENTITY>_<LOAD_TYPE>` | `m_TXN_POSTING_DLY` |
| `s_` | Session: `s_` + mapping name | `s_m_TXN_POSTING_DLY` |
| `wf_` | Workflow: `wf_` + mapping name minus `m_` | `wf_TXN_POSTING_DLY` |
| `mplt_` | Mapplet | `mplt_AUDIT_COLS` |
| `SQ_` | Source qualifier | `SQ_STG_CBS_TXN_POSTING` |
| `EXP_`/`AGG_`/`RTR_`/`FIL_`/`JNR_`/`NRM_` | Expression/Aggregator/Router/Filter/Joiner/Normalizer | `EXP_BREAK_CALC` |
| `LKP_`/`lkp_` | Lookup (uppercase = mapping-local, lowercase = reusable in SHARED) | `lkp_DIM_ACCOUNT_SK` |
| `UPD_` | Update strategy: `UPD_INS_`/`UPD_EXP_`/`UPD_UPSERT_` | `UPD_INS_FCT_TXN_POSTING` |

`<LOAD_TYPE>`: `DLY` daily, `MTH` monthly, `SCD` slowly changing dimension.

## Standard templates

- **DE-STD-002 (stage-conform-load)**: all daily fact loads. Pipeline:
  `SQ_* (SQL override on $$PRM_LOAD_DT) → EXP_*_CONFORM → lkp_DIM_ACCOUNT_SK
  + mplt_CCY_CONVERT_GBP → mplt_AUDIT_COLS → UPD_INS_* → target`.
- **DE-STD-004 (audit columns)**: every EDW target carries `LOAD_DT`,
  `LOAD_BATCH_ID`, `SRC_SYSTEM_CD`, `UPDATED_BY`, populated only via
  `mplt_AUDIT_COLS`.

## Tables

- Staging: `STG_<SRC>_<ENTITY>` in `CBS_STG`/`CRD_STG`/`PYH_STG`/`FIN_STG`.
- EDW: `DIM_*` dimensions, `FCT_*` facts, `AGG_*` aggregates, `REG_*`
  regulatory extract staging, `V_*` views.

## Mapping parameters

`$$PRM_LOAD_DT`, `$$PRM_BATCH_ID`, `$$PRM_SRC_SYSTEM_CD` are mandatory on all
mappings; monthly jobs add `$$PRM_MONTH_START`. Values come from the `.par`
files after token substitution.

## Source system codes

`CBS` core banking, `CMS` cards, `ATM` ATM switch, `ICS` image clearing,
`PYH` payments hub, `GPP` international gateway, `GLS` general ledger,
`EDW` warehouse-derived.
