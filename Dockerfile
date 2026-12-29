# pg_bigm alone, to mount into a PostgreSQL container: the library in /lib, the
# control and SQL files in /share/extension, and the upstream LICENSE in
# /licenses. docker-bake.hcl sets the versions.
ARG POSTGRES_VERSION
ARG OS=trixie
ARG OS_FAMILY=debian
FROM postgres:${POSTGRES_VERSION:-18}-${OS} AS postgres

FROM postgres AS tools-debian
# PG_MAJOR and PG_VERSION are the base image's own variables. libicu-dev: the
# server headers include ICU's.
RUN apt-get update \
 && apt-get install -y --no-install-recommends gcc libc6-dev libicu-dev make "postgresql-server-dev-$PG_MAJOR=$PG_VERSION" \
 && rm -rf /var/lib/apt/lists/*

FROM postgres AS tools-alpine
# The base image has the server headers.
RUN apk add --no-cache gcc icu-dev make musl-dev

FROM tools-${OS_FAMILY} AS builder
ARG PG_BIGM_VERSION
ARG PG_BIGM_COMMIT
ADD --checksum=${PG_BIGM_COMMIT} https://github.com/pgbigm/pg_bigm.git#v${PG_BIGM_VERSION} /src/pg_bigm
# with_llvm=no: PostgreSQL reads JIT bitcode only from its own $libdir.
RUN make -C /src/pg_bigm USE_PGXS=1 with_llvm=no

FROM scratch AS extension
COPY --from=builder /src/pg_bigm/LICENSE /licenses/pg_bigm/
COPY --from=builder /src/pg_bigm/pg_bigm.so /lib/
COPY --from=builder /src/pg_bigm/pg_bigm.control /src/pg_bigm/pg_bigm--*.sql /share/extension/

# Socket only: the tests of the majors run at once and can share a network.
FROM postgres AS test
COPY --from=extension / /extensions/pg_bigm/
USER postgres
RUN initdb -D /tmp/data > /dev/null \
 && pg_ctl -D /tmp/data -w start -o "-c listen_addresses='' -c extension_control_path='\$system:/extensions/pg_bigm/share' -c dynamic_library_path='\$libdir:/extensions/pg_bigm/lib'" \
 && psql -v ON_ERROR_STOP=1 -c 'CREATE EXTENSION pg_bigm' -c "SELECT show_bigm('test')"
