#!/usr/bin/env bash
# smoke-test.sh IMAGE BASE VERSION
# Runs BASE with the extension image mounted, and checks that CREATE EXTENSION
# installs pg_bigm VERSION.
set -euo pipefail
image=$1 base=$2 version=$3
name=pg-bigm-smoke
trap 'docker logs "$name"; docker rm -f "$name" > /dev/null' EXIT
docker run -d --name "$name" \
  --mount "type=image,source=$image,target=/extensions/pg_bigm" \
  -e POSTGRES_PASSWORD=postgres \
  "$base" \
  -c "extension_control_path=\$system:/extensions/pg_bigm/share" \
  -c "dynamic_library_path=\$libdir:/extensions/pg_bigm/lib"
# Over TCP: the entrypoint's first server, which runs initdb's scripts,
# listens only on the socket.
for _ in $(seq 60); do
  docker exec "$name" pg_isready -q -h 127.0.0.1 -U postgres && break
  sleep 1
done
sql() { docker exec "$name" psql -h 127.0.0.1 -U postgres -v ON_ERROR_STOP=1 -qtA -c "$1"; }
sql 'CREATE EXTENSION pg_bigm'
installed=$(sql "SELECT extversion FROM pg_extension WHERE extname = 'pg_bigm'")
if [ "$installed" != "$version" ]; then
  echo "expected pg_bigm $version, got $installed" >&2
  exit 1
fi
echo "pg_bigm $installed is installed"
