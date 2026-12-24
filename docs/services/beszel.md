# Beszel

Beszel's Hub is configured in `compose/beszel.yaml`; the host Agent is
configured separately in `compose/beszel-agent.yaml`.

## Hub

Open `http://SERVER:8091` by default and create an administrator account.
Hub data is stored in `data/beszel/hub/`. The web interface binds to
localhost by default; set `LAN_BIND_IP` for LAN access.

## Optional host Agent

After creating a system in the Hub, set `BESZEL_AGENT_KEY` and
`BESZEL_AGENT_TOKEN` in `.env`. Start the Agent with:

```bash
docker compose --env-file .env -f compose/beszel-agent.yaml up -d
```

For a local Agent, use `/beszel_socket/beszel.sock` as the host/IP in the
Hub's Add System form. The Hub and Agent share `data/beszel/socket/`. The
Agent uses host networking and mounts the Docker socket read-only to collect
container metrics; Docker socket access is highly privileged. Only run it
with credentials from your own Hub and protect access to the host.
