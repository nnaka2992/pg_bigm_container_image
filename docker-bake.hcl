// docker-bake.json holds "postgres", the PostgreSQL releases to build for and the
// OS variants of their official images: postgres-versions.yml updates it.

// The pg_bigm release and the commit of its tag: Renovate updates them.
pg_bigm_version = "1.2-20261118"
pg_bigm_commit  = "a372ba66e192bc2cdc9dfe6e482d167fecc9a1c2"

variable "IMAGE" {
  default = "pg_bigm"
}

variable "REVISION" {
  default = ""
}

// One image for each official postgres image, such as 18.7-trixie, tagged alike:
// the default Debian also without its name, and the default Alpine as "alpine".
target "default" {
  name   = "pg${name(image)}"
  matrix = { image = images }
  target = "extension"
  args = {
    POSTGRES_TAG    = "${image.version}-${image.os}"
    OS_FAMILY       = length(regexall("^alpine", image.os)) > 0 ? "alpine" : "debian"
    PG_BIGM_VERSION = pg_bigm_version
    PG_BIGM_COMMIT  = pg_bigm_commit
  }
  tags = flatten([
    for version in [pg_bigm_version, split("-", pg_bigm_version)[0]] : [
      for suffix in image.suffixes : "${IMAGE}:${major(image)}-${version}${suffix}"
    ]
  ])
  labels = {
    "org.opencontainers.image.source"      = "https://github.com/nnaka2992/pg_bigm_container_image"
    "org.opencontainers.image.revision"    = REVISION
    "org.opencontainers.image.version"     = pg_bigm_version
    "org.opencontainers.image.description" = "pg_bigm for PostgreSQL ${major(image)} on ${image.os}"
    "org.opencontainers.image.licenses"    = "PostgreSQL"
  }
}

// Installs the extension in the postgres image; produces nothing.
target "test" {
  name     = "test-pg${name(image)}"
  matrix   = { image = images }
  inherits = ["pg${name(image)}"]
  target   = "test"
  tags     = []
  output   = ["type=cacheonly"]
}

images = flatten([
  for release in postgres : [
    for os in release.variants : {
      version = release.version
      os      = os
      suffixes = concat(
        ["-${os}"],
        os == release.debian ? [""] : [],
        os == "alpine${release.alpine}" ? ["-alpine"] : [],
      )
    }
  ]
])

function "major" {
  params = [image]
  result = split(".", image.version)[0]
}

// Such as 18-alpine3-25: a target's name cannot have dots.
function "name" {
  params = [image]
  result = "${major(image)}-${replace(image.os, ".", "-")}"
}
