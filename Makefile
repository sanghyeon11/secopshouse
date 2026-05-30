COMPOSE_FILE := infra/docker-compose/docker-compose.yml

.PHONY: compose-up compose-down compose-logs compose-ps

compose-up:
	docker compose -f $(COMPOSE_FILE) up -d

compose-down:
	docker compose -f $(COMPOSE_FILE) down

compose-logs:
	docker compose -f $(COMPOSE_FILE) logs -f

compose-ps:
	docker compose -f $(COMPOSE_FILE) ps
