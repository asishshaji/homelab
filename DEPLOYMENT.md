# Deployment

## Prepare the host

Install Docker Engine and the Compose plugin, then configure the host's
storage, firewall, and LAN address. Reserve a stable LAN address before using
Pi-hole or publishing any interface to the LAN.

## Configure

From the repository root:

```bash
cp .env.example .env
```

Edit `.env` locally. Set `PUID`, `PGID`, and `TZ`; replace all secret
placeholders with unique generated values. Set `LAN_BIND_IP` to the server's
LAN address only if LAN access is intended. Review all storage locations
before first start.

The complete Compose file includes the Beszel Agent, so
`BESZEL_AGENT_KEY` and `BESZEL_AGENT_TOKEN` must be configured. For initial
Beszel setup, start the Hub independently, create its admin account and a
system, then copy that system's key and token into `.env`:

```bash
docker compose --env-file .env -f compose/beszel.yaml up -d
```

Set all other required credentials as described in `.env.example` and the
relevant [service guides](docs/services/README.md).

## Validate and deploy

Validate without starting containers:

```bash
docker compose --env-file .env -f compose/compose.yaml config --quiet
```

Start or update the stack:

```bash
docker compose --env-file .env -f compose/compose.yaml up -d
```

Use the [service guide index](docs/services/README.md) for service-specific
startup, first-login, port, and dependency instructions. Immich and
Paperless-ngx use the shared PostgreSQL stack.

## Operate

```bash
docker compose --env-file .env -f compose/compose.yaml ps
docker compose --env-file .env -f compose/compose.yaml logs -f SERVICE
docker compose --env-file .env -f compose/compose.yaml restart SERVICE
```

Do not use `down -v` on a deployment with data to preserve. Before changing
database versions, storage paths, or persistent mounts, verify backups and
the affected service's upgrade procedure.
