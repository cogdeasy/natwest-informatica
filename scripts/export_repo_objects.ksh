#!/bin/ksh
#-------------------------------------------------------------------------------
# Script  : export_repo_objects.ksh
# Purpose : Refresh the folder exports checked into this repository from the
#           PROD PowerCenter repository (REP_EDW_PROD) using pmrep.
#           Run quarterly, or after any production release, then commit.
# Owner   : EDW Batch Support
#-------------------------------------------------------------------------------
set -u

INFA_HOME=/opt/informatica/10.4.0
PMREP=${INFA_HOME}/server/bin/pmrep
EXPORT_DIR=${1:-/opt/edw/repo/powercenter}

${PMREP} connect -r REP_EDW_PROD -d DOM_EDW_PROD -n svc_pmrep_ro -X INFA_PMREP_PASSWD || exit 1

for FOLDER in SHARED CUST_MDM TXN_CORE PAYMENTS FIN_RISK ; do
  print "Exporting folder ${FOLDER}..."
  ${PMREP} objectexport -f ${FOLDER} -m -s -b -r \
    -u ${EXPORT_DIR}/${FOLDER}/${FOLDER}_export.xml
  if [[ $? -ne 0 ]]; then
    print -u2 "ERROR: export failed for ${FOLDER}"
    exit 2
  fi
done

${PMREP} cleanup
print "Folder exports refreshed under ${EXPORT_DIR}"
exit 0
