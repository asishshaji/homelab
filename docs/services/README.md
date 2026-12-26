# Service guides

These guides describe the services in `compose/` and the defaults in
`.env.example`. Copy `.env.example` to `.env`, set the required secrets, and
review the [project setup instructions](../../README.md#configure-and-start)
before starting services.

Web interfaces bind to `127.0.0.1` by default. Set `LAN_BIND_IP` to the
server's LAN address to make them reachable from the LAN. Do not expose
administrative interfaces or services directly to the public internet.
Replace `SERVER` in example URLs with `localhost` for local access or the
server's LAN address when LAN binding is enabled.

| Service | Guide | Default access |
| --- | --- | --- |
| qBittorrent | [qBittorrent](qbittorrent.md) | `http://SERVER:8080` |
| Jellyfin | [Jellyfin](jellyfin.md) | `http://SERVER:8096` |
| Portainer | [Portainer](portainer.md) | `https://SERVER:9443` |
| Immich and PostgreSQL | [Immich](immich.md) | `http://SERVER:2283` |
| Open WebUI | [Open WebUI](openwebui.md) | `http://SERVER:3000` |
| Paperless-ngx | [Paperless-ngx](paperless-ngx.md) | `http://SERVER:8000` |
| Pi-hole | [Pi-hole](pihole.md) | `http://SERVER:8081/admin` |
| Frigate | [Frigate](frigate.md) | `http://SERVER:8971` |
| Beszel | [Beszel](beszel.md) | `http://SERVER:8091` |
| Prometheus and Grafana | [Monitoring](monitoring.md) | `http://SERVER:3001` (Grafana), `http://SERVER:9090` (Prometheus) |
| PySpark/Jupyter/Spark | [PySpark](pyspark.md) | Jupyter `http://SERVER:8888`, Spark master `http://SERVER:8082`, Spark worker `http://SERVER:8083` |

## Common Compose operations

Run these commands from the repository root:

```bash
# Validate the complete configuration
docker compose --env-file .env -f compose/compose.yaml config

# Start or update all included services
docker compose --env-file .env -f compose/compose.yaml up -d

# Follow logs for one service
docker compose --env-file .env -f compose/compose.yaml logs -f SERVICE

# Stop one service
docker compose --env-file .env -f compose/compose.yaml stop SERVICE
```

For an individual service, use its Compose file, for example:

```bash
docker compose --env-file .env -f compose/jellyfin.yaml up -d
```

Immich and Paperless both depend on the shared PostgreSQL service defined in
`compose/postgres.yaml`. Their individual Compose files include that shared
configuration when invoked through the main stack; when using standalone
files, include `compose/postgres.yaml` as documented in the root README.

## Storage and backups

Persistent application data is stored under `data/` by default, with media,
downloads, and service state in separate directories. Check the relevant
service guide and `.env.example` before changing storage paths. Back up
databases and their associated files together where a guide calls this out.
Do not treat a running database directory as a consistent backup; use the
application's backup/export facilities or a coordinated database backup.
