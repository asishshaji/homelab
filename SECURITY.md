# Security

## Secrets and configuration

- Keep `.env` private and untracked. Use `.env.example` only for documented
  variable names and non-secret placeholders.
- Use unique, strong passwords and keys for PostgreSQL, Paperless, Pi-hole,
  and Beszel. Do not put credentials in Compose YAML, documentation,
  logs, screenshots, or commits.
- Camera URLs and credentials belong in the host's Frigate configuration;
  treat that configuration as sensitive.

## Network exposure

- Web and administrative interfaces bind to localhost by default. Set
  `LAN_BIND_IP` only when LAN access is intended and firewall the host
  accordingly.
- Prometheus has no authentication in this configuration. Keep its web
  interface and Grafana restricted to trusted local/LAN access; do not expose
  them directly to the public internet.
- Do not forward administrative web interfaces, DNS, or media service
  management ports directly from the public internet. Use a VPN or a
  properly secured remote-access gateway.
- Pi-hole DNS ports and qBittorrent's torrenting ports are distinct from the
  localhost-bound web interface settings; review their published ports
  explicitly.
- Change generated/default credentials on first use and use individual user
  accounts where supported.

## Privileged containers and host data

- Portainer has access to `/var/run/docker.sock`; this provides broad control
  of the host. Restrict its UI to trusted administrators.
- The Beszel Agent mounts the Docker socket read-only and uses host
  networking. Protect its key and token and run it only when host metrics are
  needed.
- Do not broaden read/write mounts unnecessarily. Jellyfin's media mount is
  read-only by default.
- Do not delete, reset, or replace `data/` as a cleanup step. Back up
  persistent data before database, image, or storage-layout changes.

## Vulnerability reporting

Do not publish secrets, private camera details, or sensitive host
configuration in an issue. Report security concerns privately to the
repository owner or through the hosting platform's private vulnerability
reporting feature when available.
