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

Make commands load `.env` automatically when the file exists.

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
DATABASE_USERNAME=postgres DATABASE_PASSWORD=... DATABASE_NAME=memorize_production SECRET_KEY_BASE=... OPENAI_API_KEY=... SMTP_USERNAME=... SMTP_PASSWORD=... make prod
```

Production requires `DATABASE_USERNAME`, `DATABASE_PASSWORD`, `DATABASE_NAME`, `SECRET_KEY_BASE`, `OPENAI_API_KEY`, `SMTP_USERNAME`, and `SMTP_PASSWORD` to be set explicitly.

For Beget S3 object storage, set `ACTIVE_STORAGE_SERVICE=beget_s3` and provide `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_BUCKET`, `S3_ENDPOINT`, and `S3_REGION`. For the Beget SPB bucket, `S3_ENDPOINT=https://s3.ru1.storage.beget.cloud` and `S3_REGION=ru1`.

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

## Android (Hotwire Native)

Rails now exposes Android path configuration at:

`/native/path_configuration/android_v1.json`

The Android app lives in `android/memorize-android/` and can be opened directly in Android Studio.

Quick start:

1. Start Rails with `make dev`.
2. Open `android/memorize-android/` in Android Studio.
3. Use `http://10.0.2.2:3004` as base URL in emulator debug builds.
4. Run the Android app.

For a physical device, replace `10.0.2.2` with your machine IP or use HTTPS with a reachable domain.
