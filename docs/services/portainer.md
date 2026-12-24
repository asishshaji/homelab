# Portainer

Portainer CE is configured in `compose/portainer.yaml`.

## Access and setup

- Web interface: `https://SERVER:9443` by default.
- Persistent Portainer state is stored in `data/portainer/`.
- Create the initial administrator account when opening the UI for the first
  time.

Start it with:

```bash
docker compose --env-file .env -f compose/portainer.yaml up -d
```

Portainer mounts `/var/run/docker.sock`. This grants it control over the
Docker daemon and effectively broad control of the host. Restrict access to
trusted administrators, keep the UI LAN/local-only, and never publish it
directly to the public internet.
