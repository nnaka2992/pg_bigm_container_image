// The PostgreSQL releases to build for: postgres-versions.yml updates the list.
postgres_versions = ["18.7", "19.0"]

// The pg_bigm release and the commit of its tag: Renovate updates them.
pg_bigm_version = "1.2-20261118"
pg_bigm_commit  = "a372ba66e192bc2cdc9dfe6e482d167fecc9a1c2"

variable "IMAGE" {
  default = "pg_bigm"
}

variable "REVISION" {
  default = ""
}

target "default" {
  name   = "pg${major(postgres)}"
  matrix = { postgres = postgres_versions }
  target = "extension"
  args = {
    POSTGRES_VERSION = postgres
    PG_BIGM_VERSION  = pg_bigm_version
    PG_BIGM_COMMIT   = pg_bigm_commit
  }
  tags = [
    "${IMAGE}:${major(postgres)}-${pg_bigm_version}",
    "${IMAGE}:${major(postgres)}-${split("-", pg_bigm_version)[0]}",
  ]
  labels = {
    "org.opencontainers.image.source"      = "https://github.com/nnaka2992/pg_bigm_container_image"
    "org.opencontainers.image.revision"    = REVISION
    "org.opencontainers.image.version"     = pg_bigm_version
    "org.opencontainers.image.description" = "pg_bigm for PostgreSQL ${major(postgres)}"
    "org.opencontainers.image.licenses"    = "PostgreSQL"
  }
}

// Installs the extension in a PostgreSQL server; produces nothing.
target "test" {
  name     = "test-pg${major(postgres)}"
  matrix   = { postgres = postgres_versions }
  inherits = ["pg${major(postgres)}"]
  target   = "test"
  tags     = []
  output   = ["type=cacheonly"]
}

function "major" {
  params = [version]
  result = split(".", version)[0]
}
