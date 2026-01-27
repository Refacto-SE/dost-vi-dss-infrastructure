.PHONY: help setup start stop down restart logs ps update build rebuild clean

help:
	@echo "==================================================="
	@echo "  DOST VI DSS Infrastructure - Available Commands"
	@echo "==================================================="
	@echo ""
	@echo "Setup & Configuration:"
	@echo "  make setup    - First time setup (copy .env, init submodules)"
	@echo ""
	@echo "Service Management:"
	@echo "  make start    - Start all services in detached mode"
	@echo "  make stop     - Stop all running services"
	@echo "  make down     - Stop and remove containers"
	@echo "  make restart  - Restart all services"
	@echo "  make build    - Build all Docker images"
	@echo "  make rebuild  - Update submodules, rebuild images, recreate containers"
	@echo ""
	@echo "Monitoring & Logs:"
	@echo "  make logs     - Show logs from all services (follow mode)"
	@echo "  make ps       - Show status of all running containers"
	@echo ""
	@echo "Maintenance:"
	@echo "  make update   - Update all submodules to latest"
	@echo "  make clean    - Stop and remove all containers and volumes"
	@echo ""
	@echo "==================================================="

setup:
	@echo "Setting up DOST VI DSS Infrastructure..."
	@if [ ! -f .env ]; then \
		cp .env.example .env && \
		echo "✓ .env created from .env.example"; \
		echo "⚠ Please edit .env with your configuration before starting services"; \
	else \
		echo "✓ .env already exists"; \
	fi
	@echo "Initializing Git submodules..."
	@git submodule update --init --recursive
	@echo "✓ Submodules initialized"
	@echo ""
	@echo "Setup complete! Next steps:"
	@echo "  1. Edit .env with your configuration"
	@echo "  2. Run 'make start' to launch services"

start:
	@echo "Starting all services..."
	@docker-compose up -d
	@echo "✓ Services started"
	@echo "Run 'make ps' to check status or 'make logs' to view logs"

stop:
	@echo "Stopping all services..."
	@docker-compose stop
	@echo "✓ Services stopped"

down:
	@echo "Stopping and removing containers..."
	@docker-compose down
	@echo "✓ Containers removed"

restart:
	@echo "Restarting all services..."
	@docker-compose restart
	@echo "✓ Services restarted"

build:
	@echo "Building all Docker images..."
	@docker-compose build
	@echo "✓ Build complete"

rebuild:
	@echo "Updating submodules to latest remotes..."
	@$(MAKE) update
	@echo "Rebuilding all Docker images (pulling latest base layers)..."
	@docker-compose build --pull
	@echo "Recreating containers with rebuilt images..."
	@docker-compose up -d --build
	@echo "✓ Rebuild complete"

logs:
	@echo "Showing logs (Ctrl+C to exit)..."
	@docker-compose logs -f

ps:
	@echo "Service Status:"
	@echo ""
	@docker-compose ps

update:
	@echo "Updating all submodules..."
	@git submodule update --remote --merge
	@echo "✓ Submodules updated"
	@echo ""
	@echo "⚠ Submodules have been updated. Next steps:"
	@echo "  1. Review changes: git status"
	@echo "  2. Commit submodule updates: git add . && git commit -m 'chore: update submodules'"
	@echo "  3. Restart services: make restart"

clean:
	@echo "Cleaning up all containers, networks, and volumes..."
	@docker-compose down -v
	@echo "✓ Cleanup complete"
	@echo ""
	@echo "All data has been removed. Run 'make setup && make start' to start fresh."