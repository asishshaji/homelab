# Architecture

## Overview

This repository is an infrastructure-as-code project for a single Linux
server. Docker Compose runs media, document, photo, monitoring, DNS, camera,
analysis, and file-access services. Most services use their upstream container images.

`compose/compose.yaml` includes the service definitions. Each service has a
separate Compose file so it can also be started or managed independently.
`.env` supplies per-host ports, paths, credentials, and application settings;
the committed `.env.example` documents the supported configuration surface.

## Components and relationships

- **Media:** qBittorrent writes downloads to the shared downloads directory.
  Jellyfin reads media from the shared media directory.
- **Photos:** Immich uses its server, machine-learning service, Valkey, and
  the shared PostgreSQL database.
- **Documents:** Paperless-ngx uses its webserver, Redis broker, and the same
  PostgreSQL container as Immich, but a separate database and database user.
- **Monitoring:** Beszel Hub stores its state separately from the optional
  host Agent. Prometheus stores time-series data and Grafana is provisioned
  with Prometheus as its default data source. Prometheus collects metrics,
  and Grafana provides dashboards over the Compose private network.
- **Spark analysis:** Jupyter provides the interactive PySpark entry point.
  Spark executors run on a private Compose network with a dedicated master and
  configurable worker resources.
- **DNS and cameras:** Pi-hole serves DNS; Frigate stores its configuration
  and recordings on host-mounted paths.
- **Administration and AI:** Portainer manages Docker through the host socket.
  Open WebUI connects to Ollama on the Docker host by default.

See [service guides](docs/services/README.md) for ports, setup, and operational
details.

## Persistence

Application state is stored in host bind mounts under `data/` by default.
Storage locations can be overridden with variables in `.env.example`. The
`data/` tree contains live user and application data and must not be deleted
or replaced as part of routine code changes. Prometheus and Grafana run with
the configured `PUID`/`PGID`; their data directories must be writable by
that user and group.

PostgreSQL is shared as a container, not as a shared application schema:
Immich and Paperless use separate databases. See [DATABASE.md](DATABASE.md)
for backup and data-handling notes.

## Networking and trust boundaries

Web interfaces bind to `127.0.0.1` by default. `LAN_BIND_IP` controls the
published address for most interfaces. Pi-hole's DNS ports and qBittorrent's
torrenting ports have separate network purposes; do not assume all ports are
restricted to the LAN binding setting.

Services communicate over Compose's private network. The Beszel Agent uses
host networking, and Portainer plus the Agent mount the Docker socket. These
are privileged host integration points and must be treated as administrative
access.
