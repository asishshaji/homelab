# Jellyfin

Jellyfin is configured in `compose/jellyfin.yaml`.

## Access and libraries

- Web interface: `http://SERVER:8096` by default.
- The host `data/media/` directory is mounted at `/media` inside the container
  as read-only.
- Configuration and cache are stored separately under `data/jellyfin/`.

Complete the first-run wizard in the web interface and create libraries using
the relevant paths under `/media`. Add or organize media on the host under
`MEDIA_LOCATION`; Jellyfin cannot change files through its read-only mount.

The web interface binds to localhost by default. Set `LAN_BIND_IP` to the
server's LAN address for LAN access, and do not expose it directly to the
public internet.
