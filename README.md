# MemorizeApp

A Rails app for learning English vocabulary with flashcards and the Leitner spaced-repetition system. You add a word and its meaning, and the app uses OpenAI to generate an example sentence, a phonetic transcription and an explanation. Text-to-speech reads every word aloud.

More about the project: [pavelpestov.com/projects/memorize](https://pavelpestov.com/projects/memorize/)

<p>
  <img src="docs/screenshots/cards.webp" width="240" alt="Cards">
  <img src="docs/screenshots/learn.webp" width="240" alt="Learning">
  <img src="docs/screenshots/answer.webp" width="240" alt="Answer">
</p>

## Features

- Flashcards with Leitner boxes and review statistics
- AI-generated example sentences, transcriptions and explanations (OpenAI `gpt-4o`), cached in background jobs
- Pronunciation with OpenAI text-to-speech (`tts-1`)
- English and Russian interface, including translated emails
- Android app built with Hotwire Native (`android/memorize-android/`)

## Stack

Ruby 3.3 · Rails 8 · PostgreSQL · Hotwire · Devise · Active Storage · OpenAI API · Docker Compose · Hotwire Native (Android)

## Docker Commands

Requirements:

- Docker with Docker Compose v2.20 or newer

Copy the example environment file when you want local overrides:

```bash
cp .env.example .env
```

Docker Compose reads `.env` automatically for make commands.

The `make dev` and `make test` commands provide local defaults for `DATABASE_USERNAME`, `DATABASE_PASSWORD`, `DATABASE_NAME`, `SECRET_KEY_BASE`, `SMTP_USERNAME`, and `SMTP_PASSWORD`, so `.env` is optional for development and test runs.

Start the development environment:

```bash
make dev
```

Prepare the production database:

```bash
make prod-db-prepare
```

Refresh Postgres collation metadata after the container image or host libc changes:

```bash
make down
make prod-db-refresh-collation
```

Start the production environment:

```bash
make prod
```

Production requires `DATABASE_USERNAME`, `DATABASE_PASSWORD`, `DATABASE_NAME`, `SECRET_KEY_BASE`, `SMTP_USERNAME`, and `SMTP_PASSWORD` in `.env` or the shell environment. `OPENAI_API_KEY` is required for AI card cache generation.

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
