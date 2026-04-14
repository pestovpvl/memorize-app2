# MemorizeApp

Rails application for learning with flashcards and Leitner spaced repetition.

## Documentation

Project notes:
https://docs.google.com/document/d/1JbtIBHTA4BiqVifgnBdnM0kW3azyEPiaBAFG9AvVZ9s/edit?usp=sharing

## Docker Commands

Requirements:

- Docker with Docker Compose v2.20 or newer

Copy the example environment file when you want local overrides:

```bash
cp .env.example .env
```

The `make dev` and `make test` commands provide local defaults for `DATABASE_USERNAME`, `DATABASE_PASSWORD`, and `SECRET_KEY_BASE`, so `.env` is optional for development and test runs.

Start the development environment:

```bash
make dev
```

Prepare the production database:

```bash
DATABASE_USERNAME=postgres DATABASE_PASSWORD=... DATABASE_NAME=memorize_production SECRET_KEY_BASE=... SMTP_USERNAME=... SMTP_PASSWORD=... make prod-db-prepare
```

Start the production environment:

```bash
DATABASE_USERNAME=postgres DATABASE_PASSWORD=... DATABASE_NAME=memorize_production SECRET_KEY_BASE=... SMTP_USERNAME=... SMTP_PASSWORD=... make prod
```

Production requires `DATABASE_USERNAME`, `DATABASE_PASSWORD`, `DATABASE_NAME`, `SECRET_KEY_BASE`, `SMTP_USERNAME`, and `SMTP_PASSWORD` to be set explicitly.

Postgres stores initialized credentials and data in the named Docker volume. When switching between dev/test and production settings, use a separate `COMPOSE_PROJECT_NAME` or reset the local volume first.

If Postgres fails to start after changing major versions or switching contexts, recreate the local Docker volume:

```bash
make reset-volumes
```

Run the test suite:

```bash
make test
```

Stop the containers:

```bash
make down
```

Follow Rails logs:

```bash
make logs
```

The app runs at http://localhost:3004.
