#!/usr/bin/env bash
# smoke-test.sh IMAGE BASE PG_MAJOR
# Runs BASE with the extension image mounted: CREATE EXTENSION, then a LIKE
# search on Japanese text must use a gin_bigm_ops index and find the one
# matching row.
set -euo pipefail
image=$1 base=$2 major=$3
name=pg-bigm-smoke-$major
trap 'docker logs "$name"; docker rm -f "$name" > /dev/null' EXIT
docker run -d --name "$name" \
  --mount "type=image,source=$image,target=/extensions/pg_bigm" \
  -e POSTGRES_PASSWORD=postgres \
  "$base" \
  -c "extension_control_path=\$system:/extensions/pg_bigm/share" \
  -c "dynamic_library_path=\$libdir:/extensions/pg_bigm/lib"
# pg_bigm must come from the mount, not the base image.
docker exec "$name" sh -c '! ls /usr/lib/postgresql/*/lib/pg_bigm.so 2> /dev/null'
# Over TCP: the entrypoint's first server, which runs initdb's scripts,
# listens only on the socket.
for _ in $(seq 60); do
  docker exec "$name" pg_isready -q -h 127.0.0.1 -U postgres && break
  sleep 1
done
# One statement per call; no sequential scans, so a plan that can use the
# index does.
sql() { docker exec -e PGOPTIONS='-c enable_seqscan=off' "$name" psql -h 127.0.0.1 -U postgres -v ON_ERROR_STOP=1 -tA -c "$1"; }
server=$(sql 'SHOW server_version_num')
if [ "${server:0:2}" != "$major" ]; then
  echo "expected PostgreSQL $major, got $server" >&2
  exit 1
fi
sql 'CREATE EXTENSION pg_bigm'
sql 'CREATE TABLE smoke (doc text)'
sql "INSERT INTO smoke SELECT 'row ' || i FROM generate_series(1, 1000) AS i"
sql "INSERT INTO smoke VALUES ('PostgreSQLの全文検索'), ('pg_bigmは2-gramで検索する')"
sql 'CREATE INDEX smoke_doc ON smoke USING gin (doc gin_bigm_ops)'
sql 'ANALYZE smoke'
query="SELECT doc FROM smoke WHERE doc LIKE likequery('全文検索')"
plan=$(sql "EXPLAIN $query")
printf '%s\n' "$plan"
if ! grep -q 'Bitmap Index Scan on smoke_doc' <<< "$plan"; then
  echo "the query does not use the gin_bigm_ops index" >&2
  exit 1
fi
rows=$(sql "$query")
printf '%s\n' "$rows"
if [ "$rows" != 'PostgreSQLの全文検索' ]; then
  echo "expected the one row with 全文検索" >&2
  exit 1
fi
