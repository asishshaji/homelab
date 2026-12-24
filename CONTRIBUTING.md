# Contributing

## Before changing the project

1. Read [AGENTS.md](AGENTS.md), [ARCHITECTURE.md](ARCHITECTURE.md), and the
   guide for the affected service.
2. Check `git status` and preserve existing user changes.
3. Use `.env.example` to understand configuration. Never include a real `.env`
   file or secret in a change.

## Change conventions

- Keep changes narrowly scoped and follow existing Compose and Python
  patterns.
- Keep services in separate `compose/<service>.yaml` files and include them
  from `compose/compose.yaml` when they belong in the default stack.
- Make persistent paths and host ports configurable through `.env.example`
  when that matches neighboring services.
- Keep web interfaces localhost-bound by default. Document any port or access
  change and its security implications.
- Preserve host data paths and avoid destructive database or volume changes.
- Update the root README and focused service guides when setup, ports, paths,
  dependencies, or operational behavior changes.

## Submitting a change

Run the relevant checks from [TESTING.md](TESTING.md), inspect the diff, and
ensure no secrets or runtime data are included. Keep commit messages concise
and describe the user-visible or operational effect.
