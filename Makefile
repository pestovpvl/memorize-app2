COMPOSE ?= docker compose
DEV_COMPOSE = $(COMPOSE) -f docker-compose.yml -f docker-compose.dev.yml
DEV_ENV = DATABASE_USERNAME=postgres DATABASE_PASSWORD=password DATABASE_NAME=memorize_development SECRET_KEY_BASE=development_secret_key_base SMTP_USERNAME=dev@example.com SMTP_PASSWORD=password
PROD_ENV = RAILS_ENV=production

.PHONY: dev console prod prod-db-prepare prod-db-refresh-collation test down reset-volumes logs

dev:
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) up -d --wait db
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) run --rm --service-ports --build web

console:
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) up -d --wait db
	RAILS_ENV=development $(DEV_ENV) $(DEV_COMPOSE) run --rm --build web bin/rails console

prod:
	$(PROD_ENV) $(COMPOSE) up --build

prod-db-prepare:
	$(PROD_ENV) $(COMPOSE) run --rm web bin/rails db:prepare

# PostgreSQL warns to rebuild affected objects first; REFRESH only records the new collation version.
prod-db-refresh-collation:
	$(PROD_ENV) $(COMPOSE) up -d --wait db
	$(PROD_ENV) $(COMPOSE) exec -T db sh -lc 'psql -U "$$POSTGRES_USER" -d postgres -c "REINDEX DATABASE postgres;"'
	$(PROD_ENV) $(COMPOSE) exec -T db sh -lc 'psql -U "$$POSTGRES_USER" -d postgres -c "ALTER DATABASE postgres REFRESH COLLATION VERSION;"'
	$(PROD_ENV) $(COMPOSE) exec -T db sh -lc 'psql -U "$$POSTGRES_USER" -d "$$DATABASE_NAME" -c "REINDEX DATABASE \"$$DATABASE_NAME\";"'
	$(PROD_ENV) $(COMPOSE) exec -T db sh -lc 'psql -U "$$POSTGRES_USER" -d "$$DATABASE_NAME" -c "ALTER DATABASE \"$$DATABASE_NAME\" REFRESH COLLATION VERSION;"'

test:
	RAILS_ENV=test $(DEV_ENV) $(COMPOSE) up -d --wait db
	RAILS_ENV=test $(DEV_ENV) $(COMPOSE) run --rm web bash -c "bin/rails db:prepare && bin/rails test"

down:
	$(DEV_ENV) $(COMPOSE) down

reset-volumes:
	$(DEV_ENV) $(COMPOSE) down -v

logs:
	$(DEV_ENV) $(COMPOSE) logs -f web
