# Testing

## Compose validation

With the required values configured in `.env`, validate the complete stack
without starting containers:

```bash
docker compose --env-file .env -f compose/compose.yaml config --quiet
```

For an individual service, use its Compose file, for example:

```bash
docker compose --env-file .env -f compose/jellyfin.yaml config --quiet
```

Compose configuration may require service credentials even during validation.
Do not print or share resolved configuration because it can contain secrets.
Validation does not test image availability, service health, LAN routing, or
hardware-dependent sensors.

## Scope of current tests

Compose files receive structural validation; service behavior and integration
with cameras, DNS, Ollama, SFTP clients, and host hardware require deployment-
specific checks.
