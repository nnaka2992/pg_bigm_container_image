# pg_bigm_container_image

[pg_bigm](https://github.com/pgbigm/pg_bigm) as an extension image for
[CloudNativePG's image volume
extensions](https://cloudnative-pg.io/documentation/current/imagevolume_extensions/).
The image is `FROM scratch` and holds only the extension: the shared library
in `/lib`, the control and SQL files in `/share/extension`, and pg_bigm's
license in `/licenses`.

This is an unofficial build. It is not affiliated with or endorsed by the
pg_bigm Development Group or the CloudNativePG project. pg_bigm is built from
its upstream release without changes. Report problems with the image here,
and problems with pg_bigm itself [upstream](https://github.com/pgbigm/pg_bigm/issues).

It builds pg_bigm 1.2-20261118 for PostgreSQL 18 and 19, on Debian trixie,
for amd64 and arm64. No images are published yet; build one with:

```sh
docker build --build-arg PG_MAJOR=18 -t pg_bigm_container_image:18-1.2 .
```

pg_bigm 1.0 and 1.1 are not supported: their sources do not compile against
PostgreSQL 18 or 19.

## With CloudNativePG

CloudNativePG 1.27 or later, on a Debian trixie PostgreSQL image, with the
image pushed to a registry that the cluster can pull from:

```yaml
apiVersion: postgresql.cnpg.io/v1
kind: Cluster
metadata:
  name: example
spec:
  instances: 1
  imageName: ghcr.io/cloudnative-pg/postgresql:18-minimal-trixie
  storage:
    size: 1Gi
  postgresql:
    extensions:
      - name: pg-bigm
        image:
          reference: <registry>/pg_bigm_container_image:18-1.2
```

pg_bigm needs no `shared_preload_libraries` entry. In each database that uses
it:

```sql
CREATE EXTENSION pg_bigm;
CREATE INDEX ON documents USING gin (body gin_bigm_ops);
SELECT * FROM documents WHERE body LIKE likequery('全文検索');
```

## License

The build files are under the [MIT License](LICENSE). pg_bigm, which the
images contain, is under the [PostgreSQL
License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE); its text is
in the images at `/licenses/pg_bigm/LICENSE`.
