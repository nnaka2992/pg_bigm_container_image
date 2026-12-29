# pg_bigm_container_image

Unofficial container images of [pg_bigm](https://github.com/pgbigm/pg_bigm), a
PostgreSQL extension for full text search with 2-grams.

An image holds only the extension, not PostgreSQL. You mount it into a
PostgreSQL container, such as the [official image](https://hub.docker.com/_/postgres).

## Tags

`ghcr.io/nnaka2992/pg_bigm_container_image:<PostgreSQL major>-<pg_bigm version>`

- `18-1.2`: the latest pg_bigm 1.2 release for PostgreSQL 18
- `18-1.2-20261118`: that pg_bigm release only

Both can be rebuilt; pin the digest to keep the exact same image. See [all
tags](https://github.com/nnaka2992/pg_bigm_container_image/pkgs/container/pg_bigm_container_image).

## Usage

You need Docker 28 or later with the [containerd image
store](https://docs.docker.com/engine/storage/containerd/), and a PostgreSQL
image of the same major on Debian trixie (amd64 or arm64).

```sh
docker pull ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2

# The two settings tell PostgreSQL where the extension is mounted.
docker run -d --name postgres \
  --mount type=image,source=ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2,target=/extensions/pg_bigm \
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
