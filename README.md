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

Use the tag for your postgres image. The tags on one line are the same image:

| postgres image | Tags |
| --- | --- |
| `postgres:19-trixie` | `19-1.2`, `19-1.2-trixie` |
| `postgres:19-bookworm` | `19-1.2-bookworm` |
| `postgres:19-alpine3.25` | `19-1.2-alpine3.25`, `19-1.2-alpine` |
| `postgres:19-alpine3.24` | `19-1.2-alpine3.24` |
| `postgres:18-trixie` | `18-1.2`, `18-1.2-trixie` |
| `postgres:18-bookworm` | `18-1.2-bookworm` |
| `postgres:18-alpine3.25` | `18-1.2-alpine3.25`, `18-1.2-alpine` |
| `postgres:18-alpine3.24` | `18-1.2-alpine3.24` |

Prefer the tags with the OS: those without its version follow the official image's defaults.

`18-1.2-trixie` is the latest build; `18-1.2-20261118-trixie` stays on that pg_bigm release.

## License

[MIT](LICENSE) for the build files; pg_bigm itself is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE).
