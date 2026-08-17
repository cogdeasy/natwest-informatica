#!/bin/ksh
#-------------------------------------------------------------------------------
# Script  : set_batch_params.ksh
# Purpose : Substitute batch tokens into a PowerCenter parameter file.
#           Tokens: %%LOAD_DT%%      -> business date (MM/DD/YYYY HH24:MI:SS)
#                   %%BATCH_ID%%     -> nightly batch id from EDW_BATCH_CTL
#                   %%ODATE%%        -> Control-M order date (YYYYMMDD)
#                   %%MONTH_START%%  -> first day of the reporting month
# Usage   : set_batch_params.ksh <template.par> <output.par> <env>
# Owner   : EDW Batch Support
#-------------------------------------------------------------------------------
set -u

SRC=${1:?} ; OUT=${2:?} ; ENVNAME=${3:?}
EDW_HOME=/opt/edw
CTLFILE=${EDW_HOME}/run/batch_ctl_${ENVNAME}.dat   # written by EDW-STG-LAND-CHECK

[[ -r ${SRC} ]] || { print -u2 "ERROR: template ${SRC} not readable" ; exit 1 ; }
[[ -r ${CTLFILE} ]] || { print -u2 "ERROR: batch control file ${CTLFILE} missing - has EDW-STG-LAND-CHECK run?" ; exit 1 ; }

# batch_ctl format: BATCH_ID|BUSINESS_DT(YYYYMMDD)
BATCH_ID=$(cut -d'|' -f1 ${CTLFILE})
BUS_DT=$(cut -d'|' -f2 ${CTLFILE})

LOAD_DT="$(print ${BUS_DT} | sed 's/\(....\)\(..\)\(..\)/\2\/\3\/\1/') 00:00:00"
MONTH_START="$(print ${BUS_DT} | sed 's/\(....\)\(..\)../\2\/01\/\1/') 00:00:00"

sed -e "s|%%LOAD_DT%%|${LOAD_DT}|g" \
    -e "s|%%BATCH_ID%%|${BATCH_ID}|g" \
    -e "s|%%ODATE%%|${BUS_DT}|g" \
    -e "s|%%MONTH_START%%|${MONTH_START}|g" \
    ${SRC} > ${OUT}

exit $?
