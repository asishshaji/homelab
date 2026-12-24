# qBittorrent

qBittorrent is configured in `compose/qbittorrent.yaml`.

## Access and storage

- Web UI: `http://SERVER:8080` by default.
- Downloads are stored in `data/downloads/` on the host and mounted as
  `/downloads` in the container.
- Configuration is stored in `data/qbittorrent/config/`.
- The Web UI binds to localhost by default. Set `LAN_BIND_IP` to the server's
  LAN address to access it from other LAN devices.

The torrenting port defaults to TCP and UDP port 6881 and is not restricted to
`LAN_BIND_IP`. Configure the host firewall and router deliberately; do not
forward the Web UI port to the public internet.

## Initial setup

Start the service with:

```bash
docker compose --env-file .env -f compose/qbittorrent.yaml up -d
```

Use the first-start credentials reported by the container/image, then change
the Web UI password.
