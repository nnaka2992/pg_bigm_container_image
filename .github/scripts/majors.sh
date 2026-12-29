#!/usr/bin/env bash
# majors.sh list            print "add <major>" and "remove <major>" for each
#                           difference between the Dockerfile and the majors
#                           that PostgreSQL supports
# majors.sh add <major>     add the major to the Dockerfile and the README
# majors.sh remove <major>  remove it
set -euo pipefail

# The first major that can load an extension from outside its own directories.
first=18

listed() { sed -n 's/^FROM .* AS pg\([0-9]*\)$/\1/p' Dockerfile; }
versions() { curl -sSfL --retry 3 "${VERSIONS_URL:-https://www.postgresql.org/versions.json}"; }

case $1 in
  list)
    versions | jq -r --argjson first "$first" --arg listed "$(listed)" '
      ($listed | split("\n")) as $listed
      | [.[] | select(.supported) | .major] as $supported
      | if $supported == [] then error("no supported major") else . end
      | ($supported - $listed | map(select(tonumber >= $first)) | "add \(.[])"),
        ($listed - $supported | "remove \(.[])")'
    exit
    ;;
  add)
    minor=$(versions | jq -r --arg major "$2" '.[] | select(.major == $major) | .latestMinor')
    newest=$(listed | sort -n | tail -n 1)
    line=$(grep " AS pg$newest\$" Dockerfile)
    distro=$(sed 's/.*:[0-9.]*-\([a-z]*\)@.*/\1/' <<< "$line")
    image="docker.io/library/postgres:$2.$minor-$distro"
    digest=$(docker buildx imagetools inspect "$image" --format '{{.Manifest.Digest}}')
    sed -i "/ AS pg$newest\$/a FROM $image@$digest AS pg$2" Dockerfile
    ;;
  remove)
    sed -i "/^FROM .* AS pg$2\$/d" Dockerfile
    # The README's examples use a major that is still built.
    newest=$(listed | sort -n | tail -n 1)
    sed -i -E "s/\b$2-(1\.|trixie)/$newest-\1/g" README.md
    ;;
esac
# "18, 19 and 20" in the README.
majors=$(listed | sort -n | paste -sd, | sed 's/,/, /g; s/\(.*\), /\1 and /')
sed -i -E "s/PostgreSQL [0-9]+(, [0-9]+)*( and [0-9]+)? on\$/PostgreSQL $majors on/" README.md
