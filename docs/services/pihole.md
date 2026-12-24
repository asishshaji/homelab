# Pi-hole

Pi-hole is configured in `compose/pihole.yaml` and included in the full
Compose stack.

## Network setup

Reserve the server's LAN address in the router and set `LAN_BIND_IP` to that
address before enabling Pi-hole for other devices. The service publishes DNS
on TCP and UDP port 53 and the admin UI on port 8081 by default.

Set `PIHOLE_WEBPASSWORD` in `.env` and choose upstream resolvers with
`PIHOLE_DNS_UPSTREAMS`. The persistent configuration is stored in
`data/pihole/etc-pihole/`.

Allow DNS traffic from the intended LAN in the host firewall. Do not
forward DNS or the admin UI from the public internet. Configure the router's
DNS forwarding and client fallback carefully to avoid a DNS forwarding loop
or clients bypassing Pi-hole.

Start Pi-hole by itself with:

```bash
docker compose --env-file .env -f compose/pihole.yaml up -d
```
