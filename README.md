# MemorizeApp

Rails application for learning with flashcards and Leitner spaced repetition.

## Documentation

Project notes:
https://docs.google.com/document/d/1JbtIBHTA4BiqVifgnBdnM0kW3azyEPiaBAFG9AvVZ9s/edit?usp=sharing

## Docker Commands

Start the development environment:

```bash
make dev
```

Start the production environment:

```bash
DATABASE_NAME=memorize_production make prod
```

Production requires `DATABASE_NAME` to be set explicitly.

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
