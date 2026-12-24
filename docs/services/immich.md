# Immich

Immich is configured in `compose/immich.yaml` and uses the shared PostgreSQL
service from `compose/postgres.yaml`.

## Access and storage

- Web interface: `http://SERVER:2283` by default.
- The photo/video library is stored under `data/immich/library/`.
- PostgreSQL data is stored under `data/immich/postgres/`.
- Machine-learning cache and Immich cache are stored separately under
  `data/immich/`.
- Valkey provides the internal Redis-compatible cache/queue service.

Set `DB_PASSWORD` in `.env` before first startup. `DB_USERNAME`,
`DB_DATABASE_NAME`, and `IMMICH_VERSION` can also be adjusted there. Do not
change the database image or version without first reviewing Immich's upgrade
instructions and making a backup.

## Backup and maintenance

Back up the library and PostgreSQL database together so the database does not
refer to missing or mismatched media. Use Immich's supported backup procedure
for the database rather than copying its live data directory. Keep a separate
copy of the machine-learning cache only if you want to avoid downloading or
regenerating models.

The web interface binds to localhost by default. Set `LAN_BIND_IP` for LAN
access; use a secured remote-access path rather than exposing it directly to
the internet.
