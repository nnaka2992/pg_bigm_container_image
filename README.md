# pg_bigm_container_image

An unofficial [CloudNativePG extension
image](https://cloudnative-pg.io/documentation/current/imagevolume_extensions/)
for [pg_bigm](https://github.com/pgbigm/pg_bigm) 1.2, for PostgreSQL 18 and 19
on Debian trixie (amd64, arm64).

## Usage

Add the image for your PostgreSQL major to the `Cluster`:

```yaml
spec:
  imageName: ghcr.io/cloudnative-pg/postgresql:18-minimal-trixie
  postgresql:
    extensions:
      - name: pg-bigm
        image:
          reference: ghcr.io/nnaka2992/pg_bigm_container_image:18-1.2
```

`18-1.2` is the latest build; `18-1.2-20261118` stays on that pg_bigm release.

Then, in the database:

```sql
CREATE EXTENSION pg_bigm;
```

## License

[MIT](LICENSE) for the build files; pg_bigm itself is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE).
