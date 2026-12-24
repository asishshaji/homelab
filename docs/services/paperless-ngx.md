# Paperless-ngx

Paperless-ngx is configured in `compose/paperless-ngx.yaml`. It uses the
shared PostgreSQL service from `compose/postgres.yaml` and a dedicated Redis
broker.

## Setup and access

Set `PAPERLESS_DB_PASSWORD` and `PAPERLESS_SECRET_KEY` in `.env` before first
startup. The web interface is `http://SERVER:8000` by default. `PAPERLESS_URL`
should be set to the externally reachable HTTPS URL when using a reverse
proxy.

Place documents in `data/paperless/consume/` for automatic ingestion.
Paperless data, media, export, and consume directories are stored separately
under `data/paperless/`.

## Backups

Back up Paperless data, media, and the shared PostgreSQL database together.
Use Paperless's export tools for portable document exports; do not rely on
copying a live PostgreSQL data directory as a consistent backup.

The web interface binds to localhost by default. Set `LAN_BIND_IP` for LAN
access and do not expose the interface directly to the public internet.
