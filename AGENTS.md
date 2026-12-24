# Instructions for coding agents

This repository manages a Linux server primarily through Docker Compose. Read
this file and the documentation linked below before making changes.

## Repository map

- `compose/`: Compose definitions and PostgreSQL initialization.
- `docs/services/`: service-specific setup and operational guides.
- `data/`: runtime state and user data; do not treat as source code.
- `.env.example`: variable names and safe placeholders. `.env` contains
  private deployment settings.

## Required practices

- Make small, task-focused changes. Preserve unrelated worktree changes and
  persistent user data.
- Never read, print, copy, or commit `.env` values. Use `.env.example` for
  variable names and run Compose validation quietly when using a real `.env`.
- Do not run `docker compose up`, `down`, or commands that alter live services
  or persistent data unless the user explicitly asks for deployment or
  service operations.
- Keep web/admin ports localhost-bound by default. Review network exposure,
  host mounts, and privileges before changing a service definition.
- Do not add a service, dependency, port, or secret without a clear need.
- Update the relevant root and service documentation when changing service
  configuration, ports, storage, required environment variables, or behavior.
- Match existing YAML style.
- Avoid adding API, database, or frontend abstractions that the project does
  not use.

## Validation

- For Compose changes, validate the affected file and, when practical, the
  complete stack with `docker compose ... config --quiet`. Required variables
  must be set; never paste resolved configuration containing secrets into
  logs or responses.
- For documentation-only changes, check local Markdown links and whitespace.

## Project references

- [Architecture](ARCHITECTURE.md)
- [Contribution workflow](CONTRIBUTING.md)
- [Testing](TESTING.md)
- [Security](SECURITY.md)
- [Database and persistent state](DATABASE.md)
- [Deployment](DEPLOYMENT.md)
- [Service guides](docs/services/README.md)
