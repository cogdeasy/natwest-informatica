#!/bin/ksh
#-------------------------------------------------------------------------------
# Script  : run_sas_job.ksh
# Purpose : Wrapper to run a legacy SAS batch program on the SAS grid node.
# Usage   : run_sas_job.ksh <program.sas> <env>
# Owner   : Finance Analytics (legacy) / EDW Batch Support (scheduling only)
# Note    : These SAS jobs are tactical and pre-date the EDW batch. They read
#           the Teradata EDW tables directly via SAS/ACCESS.
#-------------------------------------------------------------------------------
set -u

PROG=${1:?"usage: $0 <program.sas> <env>"}
ENVNAME=${2:?"usage: $0 <program.sas> <env>"}

SAS_HOME=/opt/sas94
SAS_CODE=/opt/edw/repo/sas
LOGDIR=/opt/edw/logs/sas
RUNTS=$(date '+%Y%m%d_%H%M%S')

${SAS_HOME}/SASFoundation/9.4/sas \
  -sysin ${SAS_CODE}/${PROG} \
  -log ${LOGDIR}/${PROG%.sas}_${RUNTS}.log \
  -print ${LOGDIR}/${PROG%.sas}_${RUNTS}.lst \
  -sysparm ${ENVNAME} \
  -noterminal
RC=$?

if [[ ${RC} -gt 1 ]]; then     # SAS rc=1 is warnings only
  print -u2 "ERROR: ${PROG} failed rc=${RC}"
  exit ${RC}
fi
exit 0
