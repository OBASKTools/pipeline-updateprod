# syntax=docker/dockerfile:1

# This step only POSTs the generated Cypher transactions to the obask-kb Neo4j server
# over HTTP, so it needs a shell and curl. It used to be built on
# virtualflybrain/docker-vfb-neo4j:enterprise, a whole Neo4j server image that never ran here.
ARG BASE_IMAGE=alpine:3.23
FROM ${BASE_IMAGE}

# from compose args
ARG CONF_REPO
ARG CONF_BRANCH

ENV CONF_BASE=/opt/conf_base
ENV CONF_DIR=${CONF_BASE}/config/update-prod

# A set of transactions to be run one by one. A directory with *.neo4j files
VOLUME /input
ENV CSV_IMPORT_TRANSACTIONS=/input/dumps/csv_imports/transactions

RUN apk add --no-cache curl

RUN mkdir -p $CONF_BASE

COPY --chmod=755 process.sh /opt/VFB/
COPY import_ontology_transaction.neo4j /opt/VFB/

ENTRYPOINT ["/opt/VFB/process.sh"]
