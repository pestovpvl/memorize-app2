COMPOSE ?= docker compose

ifneq (,$(wildcard .env))
include .env
export
endif

DEV_COMPOSE = $(COMPOSE) -f docker-compose.yml -f docker-compose.dev.yml
DEV_ENV = DATABASE_USERNAME=postgres DATABASE_PASSWORD=password SECRET_KEY_BASE=development_secret_key_base
PROD_BASE_ENV = RAILS_ENV=production DATABASE_USERNAME=$${DATABASE_USERNAME:?DATABASE_USERNAME must be set for prod} DATABASE_PASSWORD=$${DATABASE_PASSWORD:?DATABASE_PASSWORD must be set for prod} DATABASE_NAME=$${DATABASE_NAME:?DATABASE_NAME must be set for prod} SECRET_KEY_BASE=$${SECRET_KEY_BASE:?SECRET_KEY_BASE must be set for prod} SMTP_USERNAME=$${SMTP_USERNAME:?SMTP_USERNAME must be set for prod} SMTP_PASSWORD=$${SMTP_PASSWORD:?SMTP_PASSWORD must be set for prod}
PROD_ENV = $(PROD_BASE_ENV) OPENAI_API_KEY=$${OPENAI_API_KEY:?OPENAI_API_KEY must be set for prod}

.PHONY: dev console prod prod-db-prepare test down reset-volumes logs

dev:
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) up -d --wait db
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) run --rm --service-ports --build web

console:
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) up -d --wait db
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) run --rm --build web bin/rails console

prod:
	$(PROD_ENV) $(COMPOSE) up --build

prod-db-prepare:
	$(PROD_BASE_ENV) $(COMPOSE) run --rm web bin/rails db:prepare

test:
	RAILS_ENV=test $(DEV_ENV) $(COMPOSE) up -d --wait db
	RAILS_ENV=test $(DEV_ENV) $(COMPOSE) run --rm web bash -c "bin/rails db:prepare && bin/rails test"

down:
	$(DEV_ENV) $(COMPOSE) down

reset-volumes:
	$(DEV_ENV) $(COMPOSE) down -v

logs:
	$(DEV_ENV) $(COMPOSE) logs -f web
