#!/bin/sh

set -e

echo "process started"
echo "Start: pipeline-updateprod"
echo "OBASK_TIME:"
date

## get remote configs
echo "Sourcing remote config"
source ${CONF_DIR}/config.env

SET_INDICES_QUERY=${CONF_DIR}/pdb_set_indices.neo4j

echo "* Preparing command *"
FAIL_ON_ERROR=${FAIL_ON_ERROR:-false}

RESULT=$(curl -i -X POST ${server}/db/neo4j/tx/commit -u ${user}:${password} -H 'Content-Type: application/json' -d '{"statements": [{"statement": "CREATE INDEX ON :Entity(iri)"}]}')
echo ${RESULT}
# A "case" pattern, because /bin/sh is busybox here and its [[ ]] has no glob matching
# (the earlier [[ ... != *...* ]] test never detected a failure).
case "$RESULT" in
    *'"errors":[]'*) ;;
    *)
        echo "WARNING: creating the :Entity(iri) index failed; loading will be slow without it."
        if [ "${FAIL_ON_ERROR}" = true ]; then
            echo "FAIL_ON_ERROR is set, aborting."
            exit 1
        fi
        ;;
esac
FAILED_FILES=""

# POST one transaction file and check the response. Neo4j returns HTTP 200 even when
# the Cypher fails, with the error in "errors", so the response body must be checked.
# Failures are listed at the end; with FAIL_ON_ERROR=true the first one stops the run.
run_transaction() {
    QUERY="$1"
    echo $QUERY
    date
    cat $QUERY
    RESULT=$(curl -i -X POST ${server}/db/neo4j/tx/commit -u ${user}:${password} -H 'Content-Type: application/json' -d "@${QUERY}")
    echo $RESULT
    case "$RESULT" in
        *'"errors":[]'*) ;;
        *)
            echo "ERROR: transaction failed: ${QUERY}"
            FAILED_FILES="${FAILED_FILES} $(basename ${QUERY})"
            if [ "${FAIL_ON_ERROR}" = true ]; then
                echo "FAIL_ON_ERROR is set, aborting."
                exit 1
            fi
            ;;
    esac
}

echo "Loading nodes"
for i in $CSV_IMPORT_TRANSACTIONS/nodes_*.neo4j; do
    [ -f "$i" ] || break
    run_transaction "$i"
done

echo "Loading relationships"
for i in $CSV_IMPORT_TRANSACTIONS/relationship_*.neo4j; do
    [ -f "$i" ] || break
    run_transaction "$i"
done

echo "Setting indices"
run_transaction "${SET_INDICES_QUERY}"

if [ -n "${FAILED_FILES}" ]; then
    echo "WARNING: $(echo ${FAILED_FILES} | wc -w | tr -d " ") transaction(s) failed:${FAILED_FILES}"
    echo "Set FAIL_ON_ERROR=true to stop on the first failure."
else
    echo "All transactions completed without errors."
fi

#cat ${CYPHER} | cypher-shell -u ${user} -p ${password} -a ${server} --format plain


echo "End: pipeline-updateprod"
echo "OBASK_TIME:"
date
echo "process complete"
