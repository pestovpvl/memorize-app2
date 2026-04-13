COMPOSE ?= docker compose
DEV_ENV = DATABASE_USERNAME=postgres DATABASE_PASSWORD=password SECRET_KEY_BASE=development_secret_key_base

.PHONY: dev prod prod-db-prepare test down logs

dev:
	RAILS_ENV=development $(DEV_ENV) $(COMPOSE) up --build

prod:
	RAILS_ENV=production DATABASE_USERNAME=$${DATABASE_USERNAME:?DATABASE_USERNAME must be set for prod} DATABASE_PASSWORD=$${DATABASE_PASSWORD:?DATABASE_PASSWORD must be set for prod} DATABASE_NAME=$${DATABASE_NAME:?DATABASE_NAME must be set for prod} SECRET_KEY_BASE=$${SECRET_KEY_BASE:?SECRET_KEY_BASE must be set for prod} $(COMPOSE) up --build

prod-db-prepare:
	RAILS_ENV=production DATABASE_USERNAME=$${DATABASE_USERNAME:?DATABASE_USERNAME must be set for prod} DATABASE_PASSWORD=$${DATABASE_PASSWORD:?DATABASE_PASSWORD must be set for prod} DATABASE_NAME=$${DATABASE_NAME:?DATABASE_NAME must be set for prod} SECRET_KEY_BASE=$${SECRET_KEY_BASE:?SECRET_KEY_BASE must be set for prod} $(COMPOSE) run --rm web bin/rails db:prepare

test:
	RAILS_ENV=test $(DEV_ENV) $(COMPOSE) up -d --wait db
	RAILS_ENV=test $(DEV_ENV) $(COMPOSE) run --rm web bash -c "bin/rails db:prepare && bin/rails test"

down:
	$(DEV_ENV) $(COMPOSE) down

logs:
	$(DEV_ENV) $(COMPOSE) logs -f web
