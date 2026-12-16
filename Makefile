COMPOSE_DIR := deploy/compose
ENV_FILE    := $(COMPOSE_DIR)/.env
# Prefer the Compose v2 plugin; fall back to the standalone docker-compose binary.
COMPOSE     := $(shell docker compose version >/dev/null 2>&1 && echo "docker compose" || echo docker-compose) -f $(COMPOSE_DIR)/compose.yml

.PHONY: up down logs ps clean

up: $(ENV_FILE) ## Build and start db, api and web
	$(COMPOSE) up -d --build
	@echo "web: http://localhost:3000  api: http://localhost:8080"

down: ## Stop containers (data is kept)
	$(COMPOSE) down

logs: ## Follow logs of all services
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

clean: ## Stop containers and delete the DB and uploads volumes
	$(COMPOSE) down -v

# First run only: create .env with a random JWT_SECRET.
$(ENV_FILE):
	sed "s|^JWT_SECRET=.*|JWT_SECRET=$$(openssl rand -hex 32)|" $(COMPOSE_DIR)/.env.example > $@
	@echo "created $@ (edit it to set the Google Maps API key)"
