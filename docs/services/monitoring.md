# Prometheus and Grafana

Prometheus and Grafana are configured together in `compose/prometheus.yaml`
and included in the complete stack. Prometheus scrapes its own metrics every
15 seconds. Grafana is provisioned with Prometheus as its default data
source, available inside Compose at `http://prometheus:9090`.

## Access and storage

Grafana is available at `http://SERVER:3001`; Prometheus is available at
`http://SERVER:9090`. Both interfaces bind to localhost by default. Set
`LAN_BIND_IP` to the server's LAN address when LAN access is intended. Do not
expose either interface directly to the public internet. Prometheus has no
built-in authentication in this configuration.

Prometheus time-series data and Grafana state are stored in
`data/prometheus/` and `data/grafana/` by default. Their bind-mounted
directories must be writable by the configured `PUID` and `PGID` (1000:1000
by default). Create them and set ownership before the first start if they do
not already exist:

```bash
mkdir -p data/prometheus data/grafana
sudo chown -R 1000:1000 data/prometheus data/grafana
```

If `PUID`, `PGID`, or either data location is changed in `.env`, use those
values and paths in the ownership command instead.

Grafana's initial login is `admin` / `admin`; change the password at first
login. No monitoring-specific credentials or other required environment
variables are added. To run both services independently of the full stack:

```bash
docker compose --env-file .env -f compose/prometheus.yaml up -d
```
