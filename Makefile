.PHONY: help setup start stop restart logs update dev prod build clean

help:
	@echo "Available commands:"
	@echo "  make setup    - First time setup (copy .env, init submodules)"
	@echo "  make dev      - Start development environment"
	@echo "  make prod     - Start production environment"
	@echo "  make start    - Start all services (default mode)"
	@echo "  make stop     - Stop all services"
	@echo "  make restart  - Restart all services"
	@echo "  make build    - Build all containers"
	@echo "  make logs     - Show logs"
	@echo "  make update   - Update submodules"
	@echo "  make clean    - Stop and remove all containers"

setup:
	@if [ ! -f .env ]; then cp .env.example .env && echo ".env created - please update it"; else echo ".env already exists"; fi
	git submodule update --init --recursive
	@echo "Setup complete! Edit .env then run: make dev"

dev:
	docker-compose -f docker-compose.yml -f docker-compose.dev.yml up

prod:
	docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
	@echo "Production started. View logs: make logs"

start:
	docker-compose up -d

stop:
	docker-compose down

restart:
	docker-compose restart

build:
	docker-compose build

logs:
	docker-compose logs -f

update:
	git submodule update --remote --merge
	@echo "Submodules updated. Run 'make restart' to apply changes"

clean:
	docker-compose down -v