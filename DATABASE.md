# Databases and persistent state

This project has no application-wide ORM or migration framework. The
databases belong to the services and should be maintained using each
application's supported backup and upgrade process.

## PostgreSQL

`compose/postgres.yaml` runs the PostgreSQL image used by Immich and
Paperless-ngx. The database files live under `DB_DATA_LOCATION` (default
`data/immich/postgres/`).

- Immich uses `DB_USERNAME`, `DB_PASSWORD`, and `DB_DATABASE_NAME`.
- Paperless uses its separate `PAPERLESS_DB_NAME`, `PAPERLESS_DB_USER`, and
  `PAPERLESS_DB_PASSWORD`.
- `compose/postgres-init/20-create-paperless-database.sh` creates the
  Paperless database/user for an initialized PostgreSQL cluster.
- Do not assume changing initialization variables will rewrite users or
  databases in an existing cluster.

Use PostgreSQL-aware backups or application-supported backups. Do not copy
the live PostgreSQL data directory as if it were a consistent database
backup. Coordinate database backups with the associated Immich library and
Paperless media/data directories.

## SQLite and service-owned state

Beszel Hub keeps service-owned persistent state in its configured bind mount.
Do not edit its database files directly. Other services also own persistent
data under `data/`; consult their guides and upstream backup documentation.

## Schema and upgrade changes

Before changing PostgreSQL images, database versions, or persistent paths:

1. Read the upstream upgrade and compatibility notes for the affected
   service.
2. Make and verify a restorable backup.
3. Preserve service-specific ownership and permissions.
4. Update this document and the relevant service guide if the data layout or
   backup procedure changes.
