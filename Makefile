.PHONY: help setup start stop down restart logs ps update build rebuild clean

# Color codes for better visibility
RED=\033[0;31m
GREEN=\033[0;32m
YELLOW=\033[1;33m
BLUE=\033[0;34m
NC=\033[0m # No Color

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
	@echo "  make update   - Update all submodules to branch tracked in .gitmodules"
	@echo "  make clean    - Stop and remove all containers and volumes"
	@echo ""
	@echo "==================================================="
	@echo ""
	@$(MAKE) show-branch-info

show-branch-info:
	@echo "$(BLUE)Current Branch Context:$(NC)"
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	echo "  Infra branch: $(YELLOW)$$CURRENT_BRANCH$(NC)"; \
	echo "  Submodules will track: $(YELLOW)$$CURRENT_BRANCH$(NC) branches"; \
	echo ""

setup:
	@echo "Setting up DOST VI DSS Infrastructure..."
	@if [ ! -f .env ]; then \
		cp .env.example .env && \
		echo "$(GREEN)✓$(NC) .env created from .env.example"; \
		echo "$(YELLOW)⚠$(NC) Please edit .env with your configuration before starting services"; \
	else \
		echo "$(GREEN)✓$(NC) .env already exists"; \
	fi
	@echo "Initializing Git submodules..."
	@git submodule update --init --recursive
	@echo "$(GREEN)✓$(NC) Submodules initialized"
	@echo ""
	@echo "Setup complete! Next steps:"
	@echo "  1. Edit .env with your configuration"
	@echo "  2. Run 'make start' to launch services"

start:
	@echo "Starting all services..."
	@docker-compose up -d
	@echo "$(GREEN)✓$(NC) Services started"
	@echo "Run 'make ps' to check status or 'make logs' to view logs"

stop:
	@echo "Stopping all services..."
	@docker-compose stop
	@echo "$(GREEN)✓$(NC) Services stopped"

down:
	@echo "Stopping and removing containers..."
	@docker-compose down
	@echo "$(GREEN)✓$(NC) Containers removed"

restart:
	@echo "Restarting all services..."
	@docker-compose restart
	@echo "$(GREEN)✓$(NC) Services restarted"

build:
	@echo "Building all Docker images..."
	@docker-compose build
	@echo "$(GREEN)✓$(NC) Build complete"

rebuild:
	@echo "$(YELLOW)Updating submodules to latest tracked branches...$(NC)"
	@$(MAKE) update
	@echo "Rebuilding all Docker images (pulling latest base layers)..."
	@docker-compose build --pull
	@echo "Recreating containers with rebuilt images..."
	@docker-compose up -d
	@echo "$(GREEN)✓$(NC) Rebuild complete"

logs:
	@echo "Showing logs (Ctrl+C to exit)..."
	@docker-compose logs -f

ps:
	@echo "Service Status:"
	@echo ""
	@docker-compose ps

update:
	@echo "$(YELLOW)Updating all submodules...$(NC)"
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	echo "$(BLUE)Current infra branch: $$CURRENT_BRANCH$(NC)"; \
	echo "$(BLUE)Updating submodules to their respective $$CURRENT_BRANCH branches...$(NC)"; \
	git submodule update --remote --merge
	@echo "$(GREEN)✓$(NC) Submodules updated"
	@echo ""
	@echo "Submodule status:"
	@git submodule foreach 'echo "  $(YELLOW)$$name$(NC) → $$(git rev-parse --abbrev-ref HEAD)"'
	@echo ""
	@echo "$(YELLOW)⚠$(NC) Submodules have been updated. Next steps:"
	@echo "  1. Review changes: git status"
	@echo "  2. Test the integration: make restart"
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	if [ "$$CURRENT_BRANCH" = "staging" ]; then \
		echo "  3. $(YELLOW)You're on staging - test thoroughly before merging to main$(NC)"; \
	else \
		echo "  3. Commit submodule updates: git add . && git commit -m 'chore: update submodules'"; \
	fi

clean:
	@echo "Cleaning up all containers, networks, and volumes..."
	@docker-compose down -v
	@echo "$(GREEN)✓$(NC) Cleanup complete"
	@echo ""
	@echo "All data has been removed. Run 'make setup && make start' to start fresh."