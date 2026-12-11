# OBASK Knowledge Graph Update Pipeline

Updates the OBASK Knowledge Graph with the latest data.

WARNING:_OBASK tools originated with work carried out to support the [Virtual Fly Brain](virtualflybrain.org) project, the [Allen Cell-Type Knowledge Explorer](https://knowledge.brain-map.org/celltypes) and the [Cell Annotation Platform](celltype.info). Work to split this out into OBASK tools is currently ongoing and so code on this repo should be considered Alpha and may be subject to breaking changes._

## Error handling

Every transaction (the `:Entity(iri)` index, each `nodes_*.neo4j` and `relationship_*.neo4j` from the dumps step, and `pdb_set_indices.neo4j`) is POSTed to Neo4j's HTTP endpoint. Neo4j returns HTTP 200 even when the Cypher fails, so each response is checked for an empty `"errors"` list.

| Variable | Default | Effect |
|---|---|---|
| `FAIL_ON_ERROR` | `false` | `false`: failed transactions are reported as they happen and listed in a `WARNING` at the end. The run still completes, as before. `true`: the run stops with exit code 1 at the first failed transaction. |

Set it in the project's `config/update-prod/config.env` or as a container environment variable.
