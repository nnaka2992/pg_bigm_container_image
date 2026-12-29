# pg_bigm alone, to mount into a PostgreSQL container: the library in /lib, the
# control and SQL files in /share/extension, and the upstream LICENSE in
# /licenses.
# Built once per PostgreSQL major, with --build-arg PG_MAJOR=<major>. The
# pg<major> stages below are the only list of the majors: the workflows build
# each of them.
ARG PG_MAJOR
FROM docker.io/library/postgres:18.7-trixie@sha256:6ffe8a1f493d046f17c6ba72238347d9b9c63bf90d1dd385ecee394942eaf8bc AS pg18
FROM docker.io/library/postgres:19.0-trixie@sha256:a3b48114862b375a73475637947e96ac529f8833eb805f85e9b3c7257e5f03e8 AS pg19

FROM pg${PG_MAJOR} AS builder
# PG_MAJOR and PG_VERSION here are the base image's own variables, so the
# headers are those of its PostgreSQL. libicu-dev: the headers include ICU's.
RUN apt-get update \
 && apt-get install -y --no-install-recommends gcc libc6-dev libicu-dev make "postgresql-server-dev-$PG_MAJOR=$PG_VERSION" \
 && rm -rf /var/lib/apt/lists/*
# The release, and the commit of its tag v<release>, which is what is built.
ARG PG_BIGM_VERSION=1.2-20261118
ARG PG_BIGM_COMMIT=a372ba66e192bc2cdc9dfe6e482d167fecc9a1c2
ADD https://github.com/pgbigm/pg_bigm.git#${PG_BIGM_COMMIT} /src/pg_bigm
# with_llvm=no: no JIT bitcode, which PostgreSQL reads only from its own
# $libdir, never from an extension image.
RUN make -C /src/pg_bigm USE_PGXS=1 with_llvm=no

FROM scratch
COPY --from=builder /src/pg_bigm/LICENSE /licenses/pg_bigm/
COPY --from=builder /src/pg_bigm/pg_bigm.so /lib/
COPY --from=builder /src/pg_bigm/pg_bigm.control /src/pg_bigm/pg_bigm--*.sql /share/extension/
