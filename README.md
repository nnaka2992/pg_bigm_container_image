# pg_bigm_container_image

Unofficial container images of [pg_bigm](https://github.com/pgbigm/pg_bigm), a
PostgreSQL extension for full text search with 2-grams.

An image holds only the extension: no PostgreSQL, no OS. You mount it into a
container of the [official postgres image](https://hub.docker.com/_/postgres),
on amd64 or arm64.

## Tags

Choose the tag for the PostgreSQL major and the OS of your postgres image:

| OS of the postgres image | PostgreSQL 18 | PostgreSQL 19 | Short tag |
| --- | --- | --- | --- |
| Debian trixie | `18-1.2-trixie` | `19-1.2-trixie` | `18-1.2`, `19-1.2` |
| Debian bookworm | `18-1.2-bookworm` | `19-1.2-bookworm` | |
| Alpine 3.25 | `18-1.2-alpine3.25` | `19-1.2-alpine3.25` | `18-1.2-alpine`, `19-1.2-alpine` |
| Alpine 3.24 | `18-1.2-alpine3.24` | `19-1.2-alpine3.24` | |

Prefer the tags that name the OS: like those of the official image, the short
ones move to another OS when the default changes.

`1.2` is the latest pg_bigm 1.2 release. To stay on one release, use its full
version, such as `18-1.2-20261118-trixie`. Any tag can be rebuilt; pin the digest
to keep the exact same image. See [all
tags](https://github.com/nnaka2992/pg_bigm_container_image/pkgs/container/pg_bigm_container_image).

## Usage

You need Docker 28 or later with the [containerd image
store](https://docs.docker.com/engine/storage/containerd/). For another postgres
image, change both tags: `postgres:19-alpine3.25` goes with `19-1.2-alpine3.25`.

```sh
docker pull ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2-trixie

# The two settings tell PostgreSQL where the extension is mounted.
docker run -d --name postgres \
  --mount type=image,source=ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2-trixie,target=/extensions/pg_bigm \
  -e POSTGRES_PASSWORD=postgres \
  postgres:18-trixie \
  -c 'extension_control_path=$system:/extensions/pg_bigm/share' \
  -c 'dynamic_library_path=$libdir:/extensions/pg_bigm/lib'

# Wait until PostgreSQL accepts connections.
docker exec postgres sh -c 'until pg_isready -q -h 127.0.0.1; do sleep 1; done'

docker exec postgres psql -U postgres -c 'CREATE EXTENSION pg_bigm'
```

## License

[MIT](LICENSE) for the build files; pg_bigm itself is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE).
