#!/bin/ksh
#-------------------------------------------------------------------------------
# Script  : check_staging_landed.ksh
# Purpose : Gate for the EDW nightly batch. Confirms all upstream staging loads
#           (CBS, cards/ATM, payments hub, GL) have completed for the business
#           date, then allocates the nightly BATCH_ID in EDW_BATCH_CTL and
#           writes the batch control file consumed by set_batch_params.ksh.
# Called  : Control-M job EDW-STG-LAND-CHECK (first job in EDW_NIGHTLY_BATCH)
# Owner   : EDW Batch Support
#-------------------------------------------------------------------------------
set -u

ENVNAME=${1:?"usage: $0 <env>"}
EDW_HOME=/opt/edw
SQLPLUS=/opt/oracle/client/bin/sqlplus
CTLFILE=${EDW_HOME}/run/batch_ctl_${ENVNAME}.dat

# Upstream feeds write completion rows to CBS_STG.STG_FEED_CONTROL.
# All four feed groups must be COMPLETE for SYSDATE-1 before we proceed.
${SQLPLUS} -s /@ORA_STG_${ENVNAME} <<'EOF' > ${EDW_HOME}/run/stg_land_check.out
SET PAGES 0 FEEDBACK OFF
SELECT COUNT(*) FROM CBS_STG.STG_FEED_CONTROL
WHERE BUSINESS_DT = TRUNC(SYSDATE-1)
  AND FEED_GROUP IN ('CBS','CRD','PYH','FIN')
  AND STATUS = 'COMPLETE';
EOF

CNT=$(tr -d ' \n' < ${EDW_HOME}/run/stg_land_check.out)
if [[ "${CNT}" != "4" ]]; then
  print -u2 "ERROR: staging not fully landed (complete feed groups: ${CNT}/4)"
  exit 1
fi

# Allocate batch id (sequence maintained in EDW_BATCH_CTL on the staging db)
BATCH_ID=$(${SQLPLUS} -s /@ORA_STG_${ENVNAME} <<'EOF' | tr -d ' \n'
SET PAGES 0 FEEDBACK OFF
SELECT CBS_STG.SEQ_EDW_BATCH_ID.NEXTVAL FROM DUAL;
EOF
)
BUS_DT=$(date -d yesterday '+%Y%m%d' 2>/dev/null || date '+%Y%m%d')

print "${BATCH_ID}|${BUS_DT}" > ${CTLFILE}
print "Batch ${BATCH_ID} opened for business date ${BUS_DT}"
exit 0
