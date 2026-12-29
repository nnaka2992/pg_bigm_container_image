# syntax=docker.io/docker/dockerfile:1.29.0@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# pg_bigm, laid out as CloudNativePG mounts an image volume extension:
# /lib and /share/extension, with the upstream LICENSE under /licenses.
# Built once per PostgreSQL major: --build-arg PG_MAJOR=18 or 19.
# The workflow reads the base images from this file.
ARG PG_MAJOR
FROM docker.io/library/postgres:18.7-trixie@sha256:6ffe8a1f493d046f17c6ba72238347d9b9c63bf90d1dd385ecee394942eaf8bc AS pg18
FROM docker.io/library/postgres:19.0-trixie@sha256:a3b48114862b375a73475637947e96ac529f8833eb805f85e9b3c7257e5f03e8 AS pg19

FROM pg${PG_MAJOR} AS builder
# PG_MAJOR and PG_VERSION here are the base image's own variables, so the
# headers are those of its PostgreSQL. libicu-dev: the headers include ICU's.
RUN apt-get update \
 && apt-get install -y --no-install-recommends gcc libc6-dev libicu-dev make "postgresql-server-dev-$PG_MAJOR=$PG_VERSION" \
 && rm -rf /var/lib/apt/lists/*
# The release tag, and the commit it must point at.
ARG PG_BIGM_VERSION=1.2-20261118
ARG PG_BIGM_COMMIT=a372ba66e192bc2cdc9dfe6e482d167fecc9a1c2
ADD --checksum=${PG_BIGM_COMMIT} https://github.com/pgbigm/pg_bigm.git#v${PG_BIGM_VERSION} /src/pg_bigm
# with_llvm=no: no JIT bitcode, which PostgreSQL reads only from its own
# $libdir, never from an extension image.
RUN make -C /src/pg_bigm USE_PGXS=1 with_llvm=no

FROM scratch
COPY --from=builder /src/pg_bigm/LICENSE /licenses/pg_bigm/
COPY --from=builder /src/pg_bigm/pg_bigm.so /lib/
COPY --from=builder /src/pg_bigm/pg_bigm.control /src/pg_bigm/pg_bigm--*.sql /share/extension/
USER 65532:65532
