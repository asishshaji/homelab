# Frigate

Frigate is configured in `compose/frigate.yaml`.

## Initial setup

On first startup Frigate creates a starter configuration. Open
`http://SERVER:8971`, use the admin credentials printed in the container
logs, and change the generated password. Add cameras from **Settings →
Global configuration → Camera management → Add Camera**.

Camera URLs and credentials belong in Frigate's configuration, not in this
repository. Review that configuration before storing it in a shared or
publicly accessible location.

## Storage, ports, and hardware

- Configuration: `data/frigate/config/`.
- Recordings: `data/frigate/storage/`.
- Authenticated UI: port 8971 by default.
- WebRTC: TCP and UDP port 8555 by default.

The unauthenticated internal API and RTSP restream ports are not published.
The UI and WebRTC ports bind to localhost by default; set `LAN_BIND_IP` for
LAN access. Hardware acceleration is not configured automatically. Consult
the [Frigate getting started guide](https://docs.frigate.video/guides/getting_started/)
for camera and hardware setup.
