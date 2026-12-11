FROM virtualflybrain/docker-vfb-neo4j:enterprise

# from compose args
ARG CONF_REPO
ARG CONF_BRANCH

ENV CONF_BASE=/opt/conf_base
ENV CONF_DIR=${CONF_BASE}/config/update-prod

# A set of transactions to be run one by one. A directory with *.neo4j files
VOLUME /input
ENV CSV_IMPORT_TRANSACTIONS=/input/dumps/csv_imports/transactions

RUN mkdir -p /opt/OBASK/backup

RUN apk update && apk add tar gzip curl wget git

RUN mkdir $CONF_BASE

COPY process.sh /opt/OBASK/
COPY import_ontology_transaction.neo4j /opt/OBASK/
# COPY pdb_set_indices.neo4j /opt/OBASK/

RUN chmod +x /opt/OBASK/process.sh

ENTRYPOINT ["/opt/OBASK/process.sh"]
