#!/bin/ksh
#-------------------------------------------------------------------------------
# Script      : run_edw_workflow.ksh
# Purpose     : Standard wrapper to start a PowerCenter workflow from Control-M.
# Usage       : run_edw_workflow.ksh <FOLDER> <WORKFLOW> <env>
#               e.g. run_edw_workflow.ksh TXN_CORE wf_TXN_POSTING_DLY prod
# Owner       : EDW Batch Support (edw-batch-support DL)
# Change ctrl : Amend only via a change record. Version history in comments below.
#
# History:
#   2018-06  A.OKONKWO    Initial version.
#   2019-02  S.PATEL      Added param file token substitution via set_batch_params.ksh
#   2021-03  J.MCALLISTER Perf workaround for s_m_TXN_GL_RECON_DLY (see NOTE below)
#   2022-11  R.HUGHES     CHG0048112 - retire legacy GL balance workflow
#
# NOTE (performance workaround, 2021-03):
#   wf_TXN_GL_RECON_DLY intermittently overran its window after the CBS
#   re-platform doubled posting volumes. Root cause: the persistent lookup
#   cache for lkp_DIM_ACCOUNT_SK goes stale after wf_CUST_ACCOUNT_DIM_DLY
#   reloads DIM_ACCOUNT, forcing a full rebuild mid-run. Workaround: purge
#   the cache files BEFORE the fact workflows start (see purge_lkp_cache
#   below). Proper fix (dynamic cache) parked - see backlog item EDW-1147.
#-------------------------------------------------------------------------------
set -u

FOLDER=${1:?"usage: $0 <FOLDER> <WORKFLOW> <env>"}
WORKFLOW=${2:?"usage: $0 <FOLDER> <WORKFLOW> <env>"}
ENVNAME=${3:?"usage: $0 <FOLDER> <WORKFLOW> <env>"}

EDW_HOME=/opt/edw
INFA_HOME=/opt/informatica/10.4.0
PMCMD=${INFA_HOME}/server/bin/pmcmd
LOGDIR=${EDW_HOME}/logs/batch
PARAM_SRC=${EDW_HOME}/repo/params/${ENVNAME}/${WORKFLOW}.par
PARAM_RUN=${EDW_HOME}/run/params/${WORKFLOW}.par
RUNTS=$(date '+%Y%m%d_%H%M%S')
LOGFILE=${LOGDIR}/${WORKFLOW}_${RUNTS}.log

# Integration service / domain per environment
case ${ENVNAME} in
  prod) INT_SVC=INT_SVC_EDW_PROD ; DOMAIN=DOM_EDW_PROD ;;
  uat)  INT_SVC=INT_SVC_EDW_UAT  ; DOMAIN=DOM_EDW_UAT  ;;
  dev)  INT_SVC=INT_SVC_EDW_DEV  ; DOMAIN=DOM_EDW_DEV  ;;
  *) print -u2 "ERROR: unknown environment '${ENVNAME}'" ; exit 2 ;;
esac

log() { print "$(date '+%Y-%m-%d %H:%M:%S') $*" | tee -a ${LOGFILE} ; }

purge_lkp_cache() {
  # 2021-03 workaround - remove stale persistent lookup cache before fact loads.
  # Only applies to workflows that use lkp_DIM_ACCOUNT_SK.
  case ${WORKFLOW} in
    wf_TXN_*|wf_PAY_*)
      log "Purging persistent lookup cache files (lkp_dim_account*) - EDW-1147 workaround"
      rm -f ${INFA_HOME}/server/infa_shared/Cache/lkp_dim_account* 2>/dev/null
      ;;
  esac
}

log "Starting ${FOLDER}/${WORKFLOW} on ${INT_SVC} (${ENVNAME})"

# Substitute %%LOAD_DT%% / %%BATCH_ID%% / %%ODATE%% / %%MONTH_START%% tokens
${EDW_HOME}/scripts/set_batch_params.ksh ${PARAM_SRC} ${PARAM_RUN} ${ENVNAME}
if [[ $? -ne 0 ]]; then
  log "ERROR: parameter substitution failed for ${PARAM_SRC}"
  exit 3
fi

purge_lkp_cache

${PMCMD} startworkflow \
  -service ${INT_SVC} -domain ${DOMAIN} \
  -uv INFA_USER -pv INFA_PASSWD \
  -folder ${FOLDER} \
  -paramfile ${PARAM_RUN} \
  -wait ${WORKFLOW} >> ${LOGFILE} 2>&1
RC=$?

if [[ ${RC} -ne 0 ]]; then
  log "ERROR: ${WORKFLOW} failed with pmcmd rc=${RC}. See ${LOGFILE} and the session log on the node."
  exit ${RC}
fi

log "SUCCESS: ${WORKFLOW} completed"
exit 0
