COMPOSE ?= docker compose

.PHONY: dev prod test down logs

dev:
	RAILS_ENV=development $(COMPOSE) up --build

prod:
	RAILS_ENV=production DATABASE_NAME=$${DATABASE_NAME:?DATABASE_NAME must be set for prod} SECRET_KEY_BASE=$${SECRET_KEY_BASE:?SECRET_KEY_BASE must be set for prod} $(COMPOSE) up --build

test:
	RAILS_ENV=test $(COMPOSE) run --rm web bash -c "bin/rails db:prepare && bin/rails test"

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f web
