# Server services

The `compose/` folder contains separate Docker Compose files for qBittorrent,
Jellyfin, Portainer, Immich, Open WebUI, Paperless-ngx, Frigate, Beszel,
Pi-hole, Prometheus, Grafana, and the PySpark/Jupyter/Spark cluster. Its
`compose.yaml` includes them all, so the whole stack can be managed together.
Immich's file also defines its cache and machine-learning services. PostgreSQL
is shared by Immich and Paperless through `compose/postgres.yaml`.

For more information, see the [service guides](./docs/services/README.md),
[architecture](./ARCHITECTURE.md), [deployment guide](./DEPLOYMENT.md),
[database notes](./DATABASE.md), [testing guide](./TESTING.md),
[contribution guide](./CONTRIBUTING.md), and [security guidance](./SECURITY.md).

## Configure and start

1. Copy `.env.example` to `.env`.
2. Set `PUID` and `PGID` to the ID of the account that should own media files
   (`id -u` and `id -g`) and choose the correct `TZ`. Replace each
   `replace-with-...` value in `.env` with a unique secret. This includes
   `DB_PASSWORD`, `PAPERLESS_DB_PASSWORD`, `PAPERLESS_SECRET_KEY`,
   and `PIHOLE_WEBPASSWORD`.
3. Adjust the storage paths in `.env` if your media, monitoring, or analysis
   data is on a separate disk. The default paths keep persistent data under
   `./data/`.
4. The complete stack includes the Beszel Agent, which requires
   `BESZEL_AGENT_KEY` and `BESZEL_AGENT_TOKEN`. For first-time setup, start
   only the Hub with `docker compose --env-file .env -f compose/beszel.yaml
   up -d`, create its admin account and a system, then put the generated key
   and token in `.env`.
5. Validate and start the complete stack:

   ```bash
   docker compose --env-file .env -f compose/compose.yaml config
   docker compose --env-file .env -f compose/compose.yaml up -d
   ```

To run or manage an individual service stack instead, pass its file, for example:

```bash
docker compose --env-file .env -f compose/qbittorrent.yaml up -d
```

Immich and Paperless require the shared PostgreSQL stack too:

```bash
docker compose --env-file .env \
  -f compose/postgres.yaml -f compose/immich.yaml up -d
docker compose --env-file .env \
  -f compose/postgres.yaml -f compose/paperless-ngx.yaml up -d
```

## Pi-hole

Pi-hole runs in `compose/pihole.yaml` and is included in the complete stack.
Before starting it, reserve the server's LAN IP in your router and set
`LAN_BIND_IP` in `.env` to that address. Replace `PIHOLE_WEBPASSWORD` with a
long random secret. Ensure the server firewall permits DNS (TCP and UDP port
53) from your LAN, and do not forward these ports from the internet.

Start Pi-hole by itself:

```bash
docker compose --env-file .env -f compose/pihole.yaml up -d
```

Its admin page is at `http://SERVER:8081/admin` by default. For automatic
router fallback, configure the router to advertise its own LAN address as DNS
to clients, then set its DNS forwarder/upstream to Pi-hole with a public
secondary resolver, if the router supports failover. Set Pi-hole's upstream
resolver independently (the example uses Cloudflare) to avoid a DNS forwarding
loop. If the router only advertises two DNS servers to clients, clients may
use the public secondary even while Pi-hole is available, bypassing filtering.

Use `docker compose --env-file .env -f compose/compose.yaml restart` to restart
the existing containers without recreating them.

The web interfaces bind to `127.0.0.1` by default. To access them from your
LAN, set `LAN_BIND_IP` to the server's LAN IP in `.env`. Do not forward the
web-interface ports to the public internet. Portainer has access to the Docker
socket and can control the host's containers.

Open the services at:

- qBittorrent: `http://SERVER:8080`
- Jellyfin: `http://SERVER:8096`
- Portainer: `https://SERVER:9443`
- Immich: `http://SERVER:2283`
- Open WebUI: `http://SERVER:3000`
- Paperless-ngx: `http://SERVER:8000`
- Frigate: `http://SERVER:8971`
- Beszel: `http://SERVER:8091`
- Prometheus: `http://SERVER:9090`
- Grafana: `http://SERVER:3001`
- Jupyter: `http://SERVER:8888`
- Spark master: `http://SERVER:8082`
- Spark worker: `http://SERVER:8083`

Replace `SERVER` with `localhost` for local access, or the server's LAN address
when `LAN_BIND_IP` is configured for LAN access.

## PySpark testing

The local testing stack runs Jupyter with a standalone Spark master and one
resource-limited worker. Start it independently:

```bash
docker compose --env-file .env -f compose/pyspark.yaml up -d
docker compose --env-file .env -f compose/pyspark.yaml logs jupyter
```

Open `http://localhost:8888` and use the `JUPYTER_TOKEN` configured in `.env`.
The Spark master UI is at `http://localhost:8082`; the worker UI is at
`http://localhost:8083`. These ports bind to localhost by default. Set
`LAN_BIND_IP` to the server's LAN address only when LAN access is intended;
do not expose the notebook or Spark UIs to the public internet.

Notebooks persist in `data/pyspark/notebooks/`, Spark worker files in
`data/pyspark/work/`, and input files in `data/pyspark/data/`. In a notebook,
connect to the cluster with:

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("local-test")
    .master("spark://spark-master:7077")
    .config("spark.driver.host", "jupyter")
    .config("spark.driver.bindAddress", "0.0.0.0")
    .getOrCreate()
)
```

Change published ports with `JUPYTER_PORT`, `SPARK_MASTER_UI_PORT`, and
`SPARK_WORKER_UI_PORT`. The Spark master RPC port remains private to the
Compose network.

Open WebUI connects to Ollama on the Docker host at port 11434 by default. If
Ollama is running elsewhere, set `OLLAMA_BASE_URL` in `.env` to its reachable
URL.

Use `docker compose --env-file .env -f compose/immich.yaml logs -f` to inspect
Immich startup logs. Use the matching `-f compose/<service>.yaml` option with
`logs` or `down` to manage an individual stack. Back up Immich's upload
directory and database together before making changes to its database image or
version.

## Paperless-ngx

Paperless-ngx includes Redis and PostgreSQL in `compose/paperless-ngx.yaml`.
Set `PAPERLESS_DB_PASSWORD` and `PAPERLESS_SECRET_KEY` in `.env` before its
first start. The web interface is available on `PAPERLESS_PORT` (8000 by
default).

Place files in `data/paperless/consume` for automatic document consumption.
Back up `data/paperless/data`, `data/paperless/media`, and
the shared PostgreSQL data in `data/immich/postgres` together. Set
`PAPERLESS_URL` to the externally reachable URL, including HTTPS, if you
configure a reverse proxy.

## Frigate

Frigate is included in the complete stack and stores its configuration and
recordings under `data/frigate/`. On first startup, it creates a starter
configuration. Open `http://SERVER:8971`, sign in with the admin credentials
printed in the container logs, change the generated password, and use
**Settings → Global configuration → Camera management → Add Camera** to add
cameras. Camera URLs and credentials are configured in Frigate, not in this
repository.

Start Frigate on its own and view its logs with:

```bash
docker compose --env-file .env -f compose/frigate.yaml up -d
docker compose --env-file .env -f compose/frigate.yaml logs -f
```

The authenticated UI and WebRTC ports bind to `LAN_BIND_IP` (localhost by
default). The unauthenticated internal API and RTSP restream port are not
published. Set up hardware acceleration separately for the server's GPU or
detector hardware; none is assumed by this generic configuration. See the
[Frigate getting started guide](https://docs.frigate.video/guides/getting_started/)
for camera and hardware configuration details.

## Beszel

Beszel's Hub is included in the complete stack and stores its data under
`data/beszel/hub/`. Open `http://SERVER:8091` and create an admin account.
The host Agent is included in the complete Compose stack and requires a system
key and token. Add a system in the Hub and put its `KEY` and `TOKEN` into
`BESZEL_AGENT_KEY` and `BESZEL_AGENT_TOKEN` in `.env`. To run only the Agent,
use its standalone Compose file:

```bash
docker compose --env-file .env -f compose/beszel-agent.yaml up -d
```

In the Hub's Add System form, use `/beszel_socket/beszel.sock` as the host/IP
for this local Agent. The Hub and Agent share the socket directory at
`data/beszel/socket/`. The Agent uses host networking for host network metrics
and mounts the Docker socket read-only to collect container metrics; access to
the Docker socket is highly privileged. The Hub web interface binds to
localhost by default. Set `LAN_BIND_IP` to the server's LAN address for LAN
access, and do not expose the interface directly to the public internet.
