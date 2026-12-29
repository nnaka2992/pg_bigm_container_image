# pg_bigm_container_image

An unofficial image that holds only the [pg_bigm](https://github.com/pgbigm/pg_bigm)
1.2 extension, to mount into a PostgreSQL container such as the [official
image](https://hub.docker.com/_/postgres). It is for the Debian
trixie images, `postgres:18-trixie` and `postgres:19-trixie` (amd64, arm64).

## Usage

With Docker 28 or later and its [containerd image
store](https://docs.docker.com/engine/storage/containerd/):

```sh
docker pull ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2
docker run -d --name postgres \
  --mount type=image,source=ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2,target=/extensions/pg_bigm \
  -e POSTGRES_PASSWORD=postgres \
  postgres:18-trixie \
  -c 'extension_control_path=$system:/extensions/pg_bigm/share' \
  -c 'dynamic_library_path=$libdir:/extensions/pg_bigm/lib'
```

Once the server accepts connections:

```sh
docker exec postgres psql -U postgres -c 'CREATE EXTENSION pg_bigm'
```

`18-1.2` is the latest build; `18-1.2-20261118` stays on that pg_bigm release.
For PostgreSQL 19, use `19-1.2` with `postgres:19-trixie`.

## License

[MIT](LICENSE) for the build files; pg_bigm itself is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE).
