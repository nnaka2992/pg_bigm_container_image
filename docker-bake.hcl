// The PostgreSQL releases to build for: postgres-versions.yml updates the list.
postgres_versions = ["18.7", "19.0"]

// The OS variants of the official postgres images, and the Debian and the Alpine
// that their short tags (18 and 18-alpine) use:
// https://github.com/docker-library/postgres/blob/master/versions.json
variants = ["trixie", "bookworm", "alpine3.25", "alpine3.24"]
default_debian = "trixie"
default_alpine = "alpine3.25"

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
  name   = "pg${major(postgres)}-${replace(os, ".", "-")}"
  matrix = { postgres = postgres_versions, os = variants }
  target = "extension"
  args = {
    POSTGRES_VERSION = postgres
    OS               = os
    OS_FAMILY        = length(regexall("^alpine", os)) > 0 ? "alpine" : "debian"
    PG_BIGM_VERSION  = pg_bigm_version
    PG_BIGM_COMMIT   = pg_bigm_commit
  }
  tags = flatten([for suffix in suffixes(os) : [
    "${IMAGE}:${major(postgres)}-${pg_bigm_version}${suffix}",
    "${IMAGE}:${major(postgres)}-${split("-", pg_bigm_version)[0]}${suffix}",
  ]])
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
  name     = "test-pg${major(postgres)}-${replace(os, ".", "-")}"
  matrix   = { postgres = postgres_versions, os = variants }
  inherits = ["pg${major(postgres)}-${replace(os, ".", "-")}"]
  target   = "test"
  tags     = []
  output   = ["type=cacheonly"]
}

function "major" {
  params = [version]
  result = split(".", version)[0]
}

// The ends of an image's tags, as in the official ones: 18-trixie is also 18,
// and 18-alpine3.25 also 18-alpine.
function "suffixes" {
  params = [os]
  result = concat(
    ["-${os}"],
    os == default_debian ? [""] : [],
    os == default_alpine ? ["-alpine"] : [],
  )
}
