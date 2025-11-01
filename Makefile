.PHONY: help install dev test lint format clean infrastructure services

GREEN=\033[0;32m
YELLOW=\033[0;33m
RED=\033[0;31m
NC=\033[0m # No Color

help: 
	@echo "$(GREEN)Finance-services Development Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

install: 
	@echo "$(GREEN)Installing dependencies...$(NC)"
	poetry install --extras all
	poetry run pre-commit install

dev: install 
	@echo "$(GREEN)Setting up development environment...$(NC)"
	poetry shell

infrastructure: 

services:

stop:

clean:

logs:

logs-service:

test:
	@echo "$(GREEN)Running tests...$(NC)"
	poetry run pytest tests/ -v --cov=shared --cov=services --cov-report=html

test-unit:
	poetry run pytest tests/unit/ -v

test-integration:
	poetry run pytest tests/integration/ -v -m integration

lint:
	@echo "$(GREEN)Running linters...$(NC)"
	poetry run black --check .
	poetry run isort --check-only .
	poetry run flake8 .
	poetry run mypy shared/ services/

format:
	@echo "$(GREEN)Formatting code...$(NC)"
	poetry run black .
	poetry run isort .

init-db:
	@echo "$(GREEN)Initializing database...$(NC)"
	poetry run python scripts/init_db.py
	poetry run alembic upgrade head

create-migration: ## Создать новую миграцию (make create-migration MESSAGE="add users table")
	@if [ -z "$(MESSAGE)" ]; then \
		echo "$(RED)Please specify MESSAGE: make create-migration MESSAGE='add users table'$(NC)"; \
		exit 1; \
	fi
	poetry run alembic revision --autogenerate -m "$(MESSAGE)"

migrate: ## Применить миграции
	poetry run alembic upgrade head

migrate-down: ## Откатить последнюю миграцию
	poetry run alembic downgrade -1

generate-openapi: ## Сгенерировать OpenAPI спецификации
	@echo "$(GREEN)Generating OpenAPI specs...$(NC)"
	poetry run python scripts/generate_openapi.py

docker-build: ## Собрать Docker образы
	@echo "$(GREEN)Building Docker images...$(NC)"
	docker-compose build

health-check: ## Проверить статус всех сервисов
	@echo "$(GREEN)Checking services health...$(NC)"
	@docker-compose ps
	@echo ""

	docker exec -it $(docker-compose ps -q postgres) psql -U eduuser -d eduplatform

db-backup: ## Создать бэкап базы данных
	@echo "$(GREEN)Creating database backup...$(NC)"
	docker exec $(docker-compose ps -q postgres) pg_dump -U eduuser eduplatform > backup_$(date +%Y%m%d_%H%M%S).sql

db-restore: ## Восстановить из бэкапа (make db-restore BACKUP=backup_20231201_120000.sql)
	@if [ -z "$(BACKUP)" ]; then \
		echo "$(RED)Please specify BACKUP file: make db-restore BACKUP=backup_20231201_120000.sql$(NC)"; \
		exit 1; \
	fi
	@if [ ! -f "$(BACKUP)" ]; then \
		echo "$(RED)Backup file $(BACKUP) not found!$(NC)"; \
		exit 1; \
	fi
	docker exec -i $(docker-compose ps -q postgres) psql -U eduuser eduplatform < $(BACKUP)

redis-shell: ## Подключиться к Redis CLI
	docker exec -it $(docker-compose ps -q redis) redis-cli

redis-monitor: ## Мониторить команды Redis
	docker exec -it $(docker-compose ps -q redis) redis-cli MONITOR

prod-build: ## Собрать продакшн образы
	@echo "$(GREEN)Building production images...$(NC)"
	docker-compose -f docker-compose.yml -f docker-compose.prod.yml build

prod-deploy: ## Задеплоить в продакшн
	@echo "$(GREEN)Deploying to production...$(NC)"
	docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

prod-logs: ## Логи продакшн
	docker-compose -f docker-compose.yml -f docker-compose.prod.yml logs -f

# Безопасность
security-scan: ## Сканирование зависимостей на уязвимости
	@echo "$(GREEN)Scanning for security vulnerabilities...$(NC)"
	poetry run safety check
	poetry run bandit -r shared/ services/ -f json -o security-report.json || true
	@echo "Security report saved to security-report.json"

# Документация
docs-serve: ## Запустить документацию локально
	@echo "$(GREEN)Starting documentation server...$(NC)"
	poetry run mkdocs serve

docs-build: ## Собрать документацию
	poetry run mkdocs build

# Очистка
clean-cache: ## Очистить кэши Python
	@echo "$(GREEN)Cleaning Python caches...$(NC)"
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2>/dev/null || true

clean-logs: ## Очистить логи Docker
	docker system prune --volumes -f


stop-local: ## Остановить все локальные сервисы
	@echo "$(RED)Stopping local services...$(NC)"
	@pkill -f "uvicorn services" || true

logs-local: ## Показать логи локальных сервисов
	tail -f logs/*.log

# По умолчанию показываем help
.DEFAULT_GOAL := help

