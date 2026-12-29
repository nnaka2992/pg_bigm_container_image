# pg_bigm_container_image

An unofficial [CloudNativePG extension
image](https://cloudnative-pg.io/documentation/current/imagevolume_extensions/)
for [pg_bigm](https://github.com/pgbigm/pg_bigm) 1.2, for PostgreSQL 18 and 19
on Debian trixie (amd64, arm64).

## Usage

No image is published yet. Build it, and push it to a registry your cluster
can pull from:

```sh
docker build --build-arg PG_MAJOR=18 -t <registry>/pg_bigm:18-1.2 .
docker push <registry>/pg_bigm:18-1.2
```

Add it to the `Cluster`:

```yaml
spec:
  imageName: ghcr.io/cloudnative-pg/postgresql:18-minimal-trixie
  postgresql:
    extensions:
      - name: pg-bigm
        image:
          reference: <registry>/pg_bigm:18-1.2
```

Then, in the database:

```sql
CREATE EXTENSION pg_bigm;
```

## License

[MIT](LICENSE) for the build files; pg_bigm itself is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE).
