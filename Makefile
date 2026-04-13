.PHONY: help setup \
        dev dev-build dev-down dev-logs dev-ps dev-ollama \
        start start-server stop down restart logs ps \
        build rebuild rebuild-server rebuild-up rebuild-server-up \
        update ollama-pull clean show-branch-info

# ─────────────────────────────────────────────────────────────────────────────
# Color codes
# ─────────────────────────────────────────────────────────────────────────────
RED    = \033[0;31m
GREEN  = \033[0;32m
YELLOW = \033[1;33m
BLUE   = \033[0;34m
CYAN   = \033[0;36m
NC     = \033[0m

# ─────────────────────────────────────────────────────────────────────────────
# Compose file combinations
# ─────────────────────────────────────────────────────────────────────────────
COMPOSE_BASE   = docker compose -f docker-compose.yml
COMPOSE_DEV    = $(COMPOSE_BASE) -f docker-compose.dev.yml
COMPOSE_PROD   = $(COMPOSE_BASE) -f docker-compose.prod.yml
COMPOSE_GPU    = $(COMPOSE_PROD) -f docker-compose.gpu.yml

# ─────────────────────────────────────────────────────────────────────────────

help:
	@echo ""
	@echo "$(CYAN)╔══════════════════════════════════════════════════════════════╗$(NC)"
	@echo "$(CYAN)║       DOST VI DSS Infrastructure — Available Commands        ║$(NC)"
	@echo "$(CYAN)╚══════════════════════════════════════════════════════════════╝$(NC)"
	@echo ""
	@echo "$(YELLOW)── SETUP ──────────────────────────────────────────────────────$(NC)"
	@echo "  $(GREEN)make setup$(NC)              First-time setup (copy .env, init submodules)"
	@echo ""
	@echo "$(YELLOW)── DEVELOPMENT (macOS / Windows — native Ollama, all others containerized) ──$(NC)"
	@echo "  $(GREEN)make dev$(NC)                Start dev stack (native Ollama on host)"
	@echo "  $(GREEN)make dev-build$(NC)          Build images for dev stack"
	@echo "  $(GREEN)make dev-down$(NC)           Stop and remove dev containers"
	@echo "  $(GREEN)make dev-logs$(NC)           Follow logs for dev stack"
	@echo "  $(GREEN)make dev-ps$(NC)             Show dev container status"
	@echo "  $(GREEN)make dev-ollama$(NC)         Show how to set up native Ollama on Mac/Windows"
	@echo ""
	@echo "$(YELLOW)── PRODUCTION (all services containerized) ────────────────────$(NC)"
	@echo "  $(GREEN)make start$(NC)              Start full prod stack (CPU-only Ollama)"
	@echo "  $(GREEN)make start-server$(NC)       Start full prod stack WITH GPU (client server)"
	@echo "  $(GREEN)make stop$(NC)               Stop prod services (keep containers)"
	@echo "  $(GREEN)make down$(NC)               Stop and remove prod containers"
	@echo "  $(GREEN)make restart$(NC)            Restart prod services"
	@echo "  $(GREEN)make logs$(NC)               Follow prod logs"
	@echo "  $(GREEN)make ps$(NC)                 Show prod container status"
	@echo ""
	@echo "$(YELLOW)── BUILD & UPDATE ─────────────────────────────────────────────$(NC)"
	@echo "  $(GREEN)make build$(NC)              Build prod images (no start)"
	@echo "  $(GREEN)make rebuild$(NC)            Update submodules + rebuild prod images"
	@echo "  $(GREEN)make rebuild-server$(NC)     Update submodules + rebuild GPU-enabled images"
	@echo "  $(GREEN)make rebuild-up$(NC)         Rebuild + start prod stack"
	@echo "  $(GREEN)make rebuild-server-up$(NC)  Rebuild + start GPU prod stack"
	@echo "  $(GREEN)make update$(NC)             Update all submodules to tracked branches"
	@echo ""
	@echo "$(YELLOW)── MAINTENANCE ────────────────────────────────────────────────$(NC)"
	@echo "  $(GREEN)make ollama-pull$(NC)        Pull the OLLAMA_MODEL into the prod container"
	@echo "  $(GREEN)make clean$(NC)              Remove all containers AND volumes (destructive)"
	@echo ""
	@echo "$(CYAN)──────────────────────────────────────────────────────────────$(NC)"
	@$(MAKE) --no-print-directory show-branch-info

show-branch-info:
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown"); \
	echo "$(BLUE)  Infra branch :$(NC) $$CURRENT_BRANCH"; \
	echo "$(BLUE)  Submodules   :$(NC) track their own branches (see .gitmodules)"; \
	echo ""

# ─────────────────────────────────────────────────────────────────────────────
# SETUP
# ─────────────────────────────────────────────────────────────────────────────

setup:
	@echo "$(CYAN)Setting up DOST VI DSS Infrastructure...$(NC)"
	@echo ""
	@if [ ! -f .env ]; then \
		cp .env.example .env && \
		echo "$(GREEN)✓$(NC) .env created from .env.example"; \
		echo "$(YELLOW)⚠$(NC)  Edit .env and fill in all variables marked with ⚠️  CHANGE"; \
	else \
		echo "$(GREEN)✓$(NC) .env already exists"; \
	fi
	@echo ""
	@echo "Initializing Git submodules..."
	@git submodule update --init --recursive
	@echo "$(GREEN)✓$(NC) Submodules initialized"
	@echo ""
	@echo "$(YELLOW)Next steps:$(NC)"
	@echo "  1. Edit $(CYAN).env$(NC) with your configuration"
	@echo "  2. For dev on Mac/Windows:  $(GREEN)make dev-ollama$(NC)  (see Ollama setup steps)"
	@echo "  3. Start dev:       $(GREEN)make dev$(NC)"
	@echo "  4. Start prod:      $(GREEN)make start$(NC)  or  $(GREEN)make start-server$(NC)  (GPU)"

# ─────────────────────────────────────────────────────────────────────────────
# DEVELOPMENT — native Ollama on macOS host
# ─────────────────────────────────────────────────────────────────────────────

dev-ollama:
	@echo ""
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Native Ollama Setup (Mac/Windows — one-time)$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "  $(YELLOW)1. Install Ollama:$(NC)"
	@echo "       macOS:   brew install ollama"
	@echo "       Windows: Download from https://ollama.com"
	@echo ""
	@echo "  $(YELLOW)2. Start Ollama:$(NC)"
	@echo "       macOS:   ollama serve (or use the Menu Bar app)"
	@echo "       Windows: Launch the Ollama application"
	@echo ""
	@echo "  $(YELLOW)3. Pull the model (one-time, ~2 GB download):$(NC)"
	@MODEL=$$(grep '^OLLAMA_MODEL=' .env 2>/dev/null | cut -d= -f2 || echo 'gemma4:e4b'); \
	echo "       ollama pull $$MODEL"
	@echo ""
	@echo "  $(YELLOW)4. Then start the dev stack:$(NC)"
	@echo "       make dev"
	@echo ""
	@echo "  $(GREEN)Why native?$(NC) Docker Desktop (Mac/Windows) has complex or limited"
	@echo "  GPU passthrough. Native Ollama uses your GPU directly (Metal on Mac,"
	@echo "  NVIDIA/AMD on Windows), making inference 10–50x faster."
	@echo ""

dev-build:
	@echo "$(CYAN)Building dev images...$(NC)"
	@$(COMPOSE_DEV) build
	@echo "$(GREEN)✓$(NC) Dev images built"

dev:
	@echo ""
	@echo "$(CYAN)Starting development stack...$(NC)"
	@echo "$(YELLOW)⚠$(NC)  Ollama must be running natively on your Mac/Windows host."
	@echo "    Run $(GREEN)make dev-ollama$(NC) to see setup steps."
	@echo ""
	@$(COMPOSE_DEV) up -d
	@echo ""
	@echo "$(GREEN)✓$(NC) Dev stack started"
	@echo ""
	@echo "  Frontend  → $(CYAN)http://localhost:$$(grep '^FRONTEND_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '3000')$(NC)"
	@echo "  Backend   → $(CYAN)http://localhost:$$(grep '^BACKEND_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '4000')$(NC)"
	@echo "  ML API    → $(CYAN)http://localhost:$$(grep '^ML_SERVICE_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '8000')/docs$(NC) (Swagger)"
	@echo "  Database  → localhost:$$(grep '^DB_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '5432')"
	@echo ""
	@echo "  Run '$(GREEN)make dev-logs$(NC)' to watch logs"

dev-down:
	@echo "Stopping dev stack..."
	@$(COMPOSE_DEV) down
	@echo "$(GREEN)✓$(NC) Dev stack removed"

dev-logs:
	@echo "$(CYAN)Dev logs (Ctrl+C to exit)...$(NC)"
	@$(COMPOSE_DEV) logs -f

dev-ps:
	@echo "$(CYAN)Dev container status:$(NC)"
	@echo ""
	@$(COMPOSE_DEV) ps

# ─────────────────────────────────────────────────────────────────────────────
# PRODUCTION — fully containerized (CPU)
# ─────────────────────────────────────────────────────────────────────────────

start:
	@echo "$(CYAN)Starting production stack (CPU)...$(NC)"
	@echo "$(YELLOW)Note:$(NC) Ollama will pull the model on first startup — this may take a few minutes."
	@$(COMPOSE_PROD) up -d
	@echo "$(GREEN)✓$(NC) Production stack started"
	@echo "  Run '$(GREEN)make ps$(NC)' to check status or '$(GREEN)make logs$(NC)' to follow logs"

# ─────────────────────────────────────────────────────────────────────────────
# PRODUCTION — fully containerized (NVIDIA GPU)
# ─────────────────────────────────────────────────────────────────────────────

start-server:
	@echo "$(CYAN)Starting production stack (NVIDIA GPU)...$(NC)"
	@echo "$(YELLOW)Note:$(NC) Requires NVIDIA drivers + NVIDIA Container Toolkit on the server."
	@echo "  Run '$(GREEN)make help$(NC)' → Server Prerequisites for setup instructions."
	@$(COMPOSE_GPU) up -d
	@echo "$(GREEN)✓$(NC) GPU-enabled production stack started"
	@echo "  Run '$(GREEN)make ps$(NC)' to check status or '$(GREEN)make logs$(NC)' to follow logs"

stop:
	@echo "Stopping prod services..."
	@$(COMPOSE_PROD) stop
	@echo "$(GREEN)✓$(NC) Services stopped (containers preserved)"

down:
	@echo "Stopping and removing prod containers..."
	@$(COMPOSE_PROD) down
	@echo "$(GREEN)✓$(NC) Prod containers removed"

restart:
	@echo "Restarting prod services..."
	@$(COMPOSE_PROD) restart
	@echo "$(GREEN)✓$(NC) Services restarted"

logs:
	@echo "$(CYAN)Prod logs (Ctrl+C to exit)...$(NC)"
	@$(COMPOSE_PROD) logs -f

ps:
	@echo "$(CYAN)Production container status:$(NC)"
	@echo ""
	@$(COMPOSE_PROD) ps

# ─────────────────────────────────────────────────────────────────────────────
# BUILD & UPDATE
# ─────────────────────────────────────────────────────────────────────────────

build:
	@echo "$(CYAN)Building all production images...$(NC)"
	@$(COMPOSE_PROD) build
	@echo "$(GREEN)✓$(NC) Build complete"

rebuild:
	@echo "$(YELLOW)Updating submodules to latest tracked branches...$(NC)"
	@$(MAKE) --no-print-directory update
	@echo "$(CYAN)Rebuilding production images (pulling latest base layers)...$(NC)"
	@$(COMPOSE_PROD) build --pull
	@echo "$(GREEN)✓$(NC) Rebuild complete (no containers started)"
	@echo "  Run '$(GREEN)make start$(NC)' or '$(GREEN)make start-server$(NC)' to launch"

rebuild-server:
	@echo "$(YELLOW)Updating submodules to latest tracked branches...$(NC)"
	@$(MAKE) --no-print-directory update
	@echo "$(CYAN)Rebuilding GPU-enabled images (pulling latest base layers)...$(NC)"
	@$(COMPOSE_GPU) build --pull
	@echo "$(GREEN)✓$(NC) GPU rebuild complete (no containers started)"
	@echo "  Run '$(GREEN)make start-server$(NC)' to launch"

rebuild-up:
	@$(MAKE) --no-print-directory rebuild
	@$(MAKE) --no-print-directory start

rebuild-server-up:
	@$(MAKE) --no-print-directory rebuild-server
	@$(MAKE) --no-print-directory start-server

update:
	@echo "$(YELLOW)Updating all submodules...$(NC)"
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	echo "$(BLUE)Infra branch: $$CURRENT_BRANCH$(NC)"; \
	git submodule update --remote --merge
	@echo "$(GREEN)✓$(NC) Submodules updated"
	@echo ""
	@echo "Submodule status:"
	@git submodule foreach 'echo "  $(YELLOW)$$name$(NC) → $$(git rev-parse --abbrev-ref HEAD)"'
	@echo ""
	@echo "$(YELLOW)⚠$(NC)  Review changes with: git status"
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	if [ "$$CURRENT_BRANCH" = "staging" ]; then \
		echo "$(YELLOW)  You are on staging — test thoroughly before merging to main$(NC)"; \
	else \
		echo "  Commit updates: git add . && git commit -m 'chore: update submodules'"; \
	fi

# ─────────────────────────────────────────────────────────────────────────────
# MAINTENANCE
# ─────────────────────────────────────────────────────────────────────────────

ollama-pull:
	@echo "$(CYAN)Ensuring Ollama container is running...$(NC)"
	@$(COMPOSE_PROD) up -d ollama
	@MODEL=$$(grep '^OLLAMA_MODEL=' .env 2>/dev/null | cut -d= -f2 || echo 'gemma4:e4b'); \
	echo "Pulling model '$$MODEL' into container..."; \
	$(COMPOSE_PROD) exec ollama ollama pull "$$MODEL"
	@echo "$(GREEN)✓$(NC) Model pulled. Restart ml-service to use the new model:"
	@echo "     docker compose -f docker-compose.yml -f docker-compose.prod.yml restart ml-service"

clean:
	@echo "$(RED)WARNING: This removes ALL containers and volumes (including database data).$(NC)"
	@echo "Press Ctrl+C to cancel, or wait 5 seconds to continue..."
	@sleep 5
	@$(COMPOSE_PROD) down -v
	@echo "$(GREEN)✓$(NC) All containers and volumes removed"
	@echo "  Run '$(GREEN)make setup && make start$(NC)' to start fresh"
