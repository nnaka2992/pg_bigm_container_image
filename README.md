# pg_bigm_container_image

An unofficial image that holds only the [pg_bigm](https://github.com/pgbigm/pg_bigm)
1.2 extension, to mount into a PostgreSQL container such as the [official
image](https://hub.docker.com/_/postgres). It is for PostgreSQL 18
and 19 on each OS of the official image (amd64, arm64).

## Usage

With Docker 28 or later and its [containerd image
store](https://docs.docker.com/engine/storage/containerd/):

```sh
docker pull ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2-trixie
docker run -d --name postgres \
  --mount type=image,source=ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2-trixie,target=/extensions/pg_bigm \
  -e POSTGRES_PASSWORD=postgres \
  postgres:18-trixie \
  -c 'extension_control_path=$system:/extensions/pg_bigm/share' \
  -c 'dynamic_library_path=$libdir:/extensions/pg_bigm/lib'
```

Once the server accepts connections:

```sh
docker exec postgres psql -U postgres -c 'CREATE EXTENSION pg_bigm'
```

Use the tag for your postgres image:

| OS of the postgres image | PostgreSQL 18 | PostgreSQL 19 | Short tags |
| --- | --- | --- | --- |
| Debian trixie | `18-1.2-trixie` | `19-1.2-trixie` | `18-1.2`, `19-1.2` |
| Debian bookworm | `18-1.2-bookworm` | `19-1.2-bookworm` | |
| Alpine 3.25 | `18-1.2-alpine3.25` | `19-1.2-alpine3.25` | `18-1.2-alpine`, `19-1.2-alpine` |
| Alpine 3.24 | `18-1.2-alpine3.24` | `19-1.2-alpine3.24` | |

Prefer the tags with the OS: the short ones follow the official image's default OS.

`18-1.2-trixie` is the latest build; `18-1.2-20261118-trixie` stays on that pg_bigm release.

## License

[MIT](LICENSE) for the build files; pg_bigm itself is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE).
