.PHONY: up down

up:
	@docker compose -f infra/docker-compose.yml run --rm airflow-init
	@docker compose -f infra/docker-compose.yml up -d postgres minio airflow-scheduler airflow-webserver superset

down:
	@docker compose -f infra/docker-compose.yml down
