.PHONY: help setup \
        dev dev-build dev-down dev-logs dev-ps dev-ollama \
        start start-server \
        mac-setup mac-build mac-prod mac-stop mac-down mac-restart mac-logs mac-ps \
        mac-dev mac-dev-build mac-dev-down mac-dev-logs mac-dev-ps \
        stop down restart logs ps \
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
SHELL_PATH     = /usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin
COMPOSE_BASE   = docker compose -f docker-compose.yml
COMPOSE_DEV    = $(COMPOSE_BASE) -f docker-compose.dev.yml
COMPOSE_PROD   = $(COMPOSE_BASE) -f docker-compose.prod.yml
COMPOSE_GPU    = $(COMPOSE_PROD) -f docker-compose.gpu.yml
COMPOSE_MAC    = $(COMPOSE_BASE) -f docker-compose.mac.yml
COMPOSE_MAC_DEV = $(COMPOSE_BASE) -f docker-compose.mac.yml -f docker-compose.mac-dev.yml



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
	@echo ""
	@echo "$(YELLOW)── PRODUCTION (macOS Apple Silicon specific) ──────────────────$(NC)"
	@echo "  $(GREEN)make mac-setup$(NC)          Install native Python/Poetry/PM2 for macOS"
	@echo "  $(GREEN)make mac-build$(NC)          Build Docker images for the mac stack"
	@echo "  $(GREEN)make mac-prod$(NC)           Start containers + native ml-service via PM2"
	@echo "  $(GREEN)make mac-stop$(NC)           Stop mac containers + PM2 process"
	@echo "  $(GREEN)make mac-down$(NC)           Remove mac containers + stop PM2"
	@echo "  $(GREEN)make mac-restart$(NC)        Restart containers + PM2 ml-service"
	@echo "  $(GREEN)make mac-logs$(NC)           Follow container logs (use pm2 logs separately)"
	@echo "  $(GREEN)make mac-ps$(NC)             Show mac container + PM2 status"
	@echo ""
	@echo "$(YELLOW)── DEVELOPMENT (macOS Apple Silicon — hot-reload) ─────────────$(NC)"
	@echo "  $(GREEN)make mac-dev$(NC)            Hot-reload dev stack (macOS native ml-service + watchers)"
	@echo "  $(GREEN)make mac-dev-build$(NC)      Build dev images for the macOS stack"
	@echo "  $(GREEN)make mac-dev-down$(NC)       Stop and remove mac-dev containers"
	@echo "  $(GREEN)make mac-dev-logs$(NC)       Follow mac-dev container logs"
	@echo "  $(GREEN)make mac-dev-ps$(NC)         Show mac-dev container + PM2 status"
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
	@echo "  4. Start prod:      $(GREEN)make start$(NC)  or  $(GREEN)make start-server$(NC)  (GPU)  or  $(GREEN)make mac-prod$(NC)  (Apple Silicon)"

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

# ─────────────────────────────────────────────────────────────────────────────
# PRODUCTION — macOS Native (Apple Silicon / MPS GPU)
# ─────────────────────────────────────────────────────────────────────────────

mac-setup:
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  macOS Native Production Setup (Apple Silicon)                 $(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "$(YELLOW)1. Install Ollama Native App$(NC)"
	@echo "   Download the Mac App from https://ollama.com and install it."
	@echo "   Ollama will run silently in your Menu Bar. No need to run 'ollama serve'."
	@echo ""
	@echo "$(YELLOW)2. Pull the required AI model$(NC)"
	@echo "   Open Terminal and run:"
	@MODEL=$$(grep '^OLLAMA_MODEL=' .env 2>/dev/null | cut -d= -f2 || echo 'gemma4:e4b'); \
	echo "   $(GREEN)ollama pull $$MODEL$(NC)"
	@echo ""
	@echo "$(YELLOW)3. Install PM2 (Process Manager for ml-service)$(NC)"
	@echo "   Assuming Node.js/NPM is already installed on the Mac server:"
	@echo "   $(GREEN)npm install -g pm2$(NC)"
	@echo ""
	@echo "$(YELLOW)4. Install Tesseract OCR (required for scanned PDF processing)$(NC)"
	@echo "   $(GREEN)brew install tesseract$(NC)"
	@echo "   This is the OCR engine used when PDFs contain image-only pages."
	@echo ""
	@echo "$(YELLOW)5. Install Python & Poetry (if not installed)$(NC)"
	@echo "   $(GREEN)brew install python@3.12$(NC)"
	@echo "   $(GREEN)curl -sSL https://install.python-poetry.org | python3.12 -$(NC)"
	@echo ""
	@echo "$(YELLOW)6. Install ml-service dependencies natively$(NC)"
	@echo "   $(GREEN)cd ml-service && poetry env use python3.12 && poetry install --with ml$(NC)"
	@echo ""
	@echo "$(GREEN)$(NC) Setup complete. You can now run 'make mac-build && make mac-prod'$(NC)"
	@echo ""

mac-build:
	@echo "$(CYAN)Building Docker images for macOS stack (frontend, backend, db)...$(NC)"
	@$(COMPOSE_MAC) build
	@echo "$(GREEN)✓$(NC) macOS Docker images built"

mac-prod:
	@echo ""
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Starting macOS Production Stack (Apple Silicon)              $(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@# ── Pre-flight: verify Ollama is running ──────────────────────────────────
	@echo "$(YELLOW)Checking Ollama is running...$(NC)"
	@if ! curl -sf http://localhost:11434/api/tags > /dev/null 2>&1; then \
		echo "$(RED)✗ Ollama is not running!$(NC)"; \
		echo "  Open the Ollama app from your Applications folder (or Menu Bar)."; \
		echo "  Then re-run: $(GREEN)make mac-prod$(NC)"; \
		exit 1; \
	fi
	@echo "$(GREEN)✓$(NC) Ollama is running"
	@echo ""
	@# ── Build env for the native ml-service ──────────────────────────────────
	@# We load the root .env, then override the vars that differ for native mode:
	@#   OLLAMA_BASE_URL  → http://localhost:11434 (native, not Docker network)
	@#   BERT_DEVICE      → mps (Apple Silicon GPU via Metal Performance Shaders)
	@echo "$(YELLOW)Starting native ml-service via PM2 (with MPS GPU + local Ollama)...$(NC)"
	@pm2 delete dss-ml-service 2>/dev/null | cat; true
	@cd ml-service && \
		ln -sf ../.env .env && \
		OLLAMA_BASE_URL=http://localhost:11434 \
		BERT_DEVICE=mps \
		pm2 start "poetry run uvicorn app.main:app --host 0.0.0.0 --port 8000" \
		--name "dss-ml-service" 2>&1 | cat
	@echo "$(YELLOW)Waiting for native ml-service health check...$(NC)"
	@for i in 1 2 3 4 5 6 7 8 9 10; do \
		if curl -sf http://localhost:8000/health > /dev/null 2>&1; then \
			echo "$(GREEN)✓$(NC) ml-service is healthy on http://localhost:8000/health"; \
			break; \
		fi; \
		if [ $$i -eq 10 ]; then \
			echo "$(RED)✗ ml-service failed to become healthy$(NC)"; \
			echo "  Common cause on macOS: missing native Poetry deps. Re-run:"; \
			echo "  $(GREEN)cd ml-service && poetry env use python3.12 && poetry install --with ml$(NC)"; \
			echo "  Recent PM2 errors:"; \
			pm2 logs dss-ml-service --err --lines 40 --nostream 2>&1 | cat; \
			exit 1; \
		fi; \
		sleep 2; \
	done
	@echo "$(GREEN)✓$(NC) ml-service started (GPU: MPS | Ollama: localhost:11434)"
	@echo ""
	@# ── Start Docker containers (frontend, backend, db) ──────────────────────
	@echo "$(YELLOW)Starting Docker containers (Frontend, Backend, DB)...$(NC)"
	@$(COMPOSE_MAC) up -d
	@echo ""
	@echo "$(GREEN)✓$(NC) macOS production stack is up!"
	@echo ""
	@echo "  Frontend  → $(CYAN)http://localhost:$$(grep '^FRONTEND_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '3000')$(NC)"
	@echo "  Backend   → $(CYAN)http://localhost:$$(grep '^BACKEND_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '4000')$(NC)"
	@echo "  ML API    → $(CYAN)http://localhost:8000/docs$(NC) (native — Swagger UI)"
	@echo ""
	@echo "  ml-service logs: $(GREEN)pm2 logs dss-ml-service$(NC)"
	@echo "  container logs:  $(GREEN)make mac-logs$(NC)"
	@echo ""

mac-stop:
	@echo "Stopping macOS production services (containers + PM2)..."
	@$(COMPOSE_MAC) stop
	@pm2 stop dss-ml-service 2>/dev/null || true
	@echo "$(GREEN)✓$(NC) macOS services stopped (containers preserved, PM2 process stopped)"

mac-down:
	@echo "Stopping and removing macOS production containers..."
	@$(COMPOSE_MAC) down
	@pm2 delete dss-ml-service 2>/dev/null || true
	@echo "$(GREEN)✓$(NC) macOS containers removed and PM2 process deleted"

mac-restart:
	@echo "Restarting macOS production services..."
	@$(COMPOSE_MAC) restart
	@pm2 restart dss-ml-service 2>/dev/null | cat || echo "$(YELLOW)⚠$(NC)  PM2 process not found — run 'make mac-prod' to start"
	@echo "$(GREEN)✓$(NC) macOS services restarted"

mac-logs:
	@echo "$(CYAN)macOS container logs (Ctrl+C to exit)...$(NC)"
	@echo "$(YELLOW)  Note: for ml-service logs run: pm2 logs dss-ml-service$(NC)"
	@echo ""
	@$(COMPOSE_MAC) logs -f

mac-ps:
	@echo "$(CYAN)macOS production status:$(NC)"
	@echo ""
	@echo "$(YELLOW)── Docker Containers ──$(NC)"
	@$(COMPOSE_MAC) ps
	@echo ""
	@echo "$(YELLOW)── PM2 Processes (native ml-service) ──$(NC)"
	@pm2 list 2>/dev/null || echo "  PM2 not running or not installed"

# ─────────────────────────────────────────────────────────────────────────────
# DEVELOPMENT — macOS Native hot-reload (Apple Silicon)
# ml-service runs natively with --reload; frontend/backend use bind mounts.
# ─────────────────────────────────────────────────────────────────────────────

mac-dev:
	@echo ""
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Starting macOS Development Stack (hot-reload)                $(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@# ── Pre-flight: verify Ollama is running ──────────────────────────────────
	@echo "$(YELLOW)Checking Ollama is running...$(NC)"
	@if ! curl -sf http://localhost:11434/api/tags > /dev/null 2>&1; then \
		echo "$(RED)✗ Ollama is not running!$(NC)"; \
		echo "  Open the Ollama app from your Applications folder (or Menu Bar)."; \
		echo "  Then re-run: $(GREEN)make mac-dev$(NC)"; \
		exit 1; \
	fi
	@echo "$(GREEN)✓$(NC) Ollama is running"
	@echo ""
	@# ── Start native ml-service with --reload via PM2 ─────────────────────────
	@echo "$(YELLOW)Starting native ml-service via PM2 (--reload, MPS GPU + local Ollama)...$(NC)"
	@pm2 delete dss-ml-service-dev 2>/dev/null | cat; true
	@cd ml-service && \
		ln -sf ../.env .env && \
		OLLAMA_BASE_URL=http://localhost:11434 \
		BERT_DEVICE=mps \
		DEBUG=True \
		LOG_LEVEL=DEBUG \
		pm2 start "poetry run uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload" \
		--name "dss-ml-service-dev" 2>&1 | cat
	@echo "$(YELLOW)Waiting for native ml-service dev health check...$(NC)"
	@for i in 1 2 3 4 5 6 7 8 9 10; do \
		if curl -sf http://localhost:8000/health > /dev/null 2>&1; then \
			echo "$(GREEN)✓$(NC) ml-service dev is healthy on http://localhost:8000/health"; \
			break; \
		fi; \
		if [ $$i -eq 10 ]; then \
			echo "$(RED)✗ ml-service dev failed to become healthy$(NC)"; \
			echo "  Common cause on macOS: missing native Poetry deps. Re-run:"; \
			echo "  $(GREEN)cd ml-service && poetry env use python3.12 && poetry install --with ml$(NC)"; \
			echo "  Recent PM2 errors:"; \
			pm2 logs dss-ml-service-dev --err --lines 40 --nostream 2>&1 | cat; \
			exit 1; \
		fi; \
		sleep 2; \
	done
	@echo "$(GREEN)✓$(NC) ml-service started with hot-reload (GPU: MPS | Ollama: localhost:11434)"
	@echo ""
	@# ── Start Docker containers with hot-reload bind mounts ───────────────────
	@echo "$(YELLOW)Starting Docker containers with hot-reload volumes (Frontend, Backend, DB)...$(NC)"
	@$(COMPOSE_MAC_DEV) up -d
	@echo ""
	@echo "$(GREEN)✓$(NC) macOS dev stack is up with hot-reload!"
	@echo ""
	@echo "  Frontend  → $(CYAN)http://localhost:$$(grep '^FRONTEND_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '3000')$(NC)"
	@echo "  Backend   → $(CYAN)http://localhost:$$(grep '^BACKEND_PORT=' .env 2>/dev/null | cut -d= -f2 || echo '4000')$(NC)"
	@echo "  ML API    → $(CYAN)http://localhost:8000/docs$(NC) (native — Swagger UI, hot-reload)"
	@echo ""
	@echo "  Changes in $(CYAN)frontend/$(NC), $(CYAN)backend/$(NC), $(CYAN)ml-service/$(NC) are reflected immediately."
	@echo ""
	@echo "  ml-service logs: $(GREEN)pm2 logs dss-ml-service-dev$(NC)"
	@echo "  container logs:  $(GREEN)make mac-dev-logs$(NC)"
	@echo ""

mac-dev-build:
	@echo "$(CYAN)Building macOS dev images...$(NC)"
	@$(COMPOSE_MAC_DEV) build
	@echo "$(GREEN)✓$(NC) macOS dev images built"

mac-dev-down:
	@echo "Stopping mac-dev stack..."
	@$(COMPOSE_MAC_DEV) down
	@pm2 delete dss-ml-service-dev 2>/dev/null || true
	@echo "$(GREEN)✓$(NC) mac-dev containers removed and PM2 dev process deleted"

mac-dev-logs:
	@echo "$(CYAN)mac-dev container logs (Ctrl+C to exit)...$(NC)"
	@echo "$(YELLOW)  Note: for ml-service logs run: pm2 logs dss-ml-service-dev$(NC)"
	@echo ""
	@$(COMPOSE_MAC_DEV) logs -f

mac-dev-ps:
	@echo "$(CYAN)macOS dev status:$(NC)"
	@echo ""
	@echo "$(YELLOW)── Docker Containers ──$(NC)"
	@$(COMPOSE_MAC_DEV) ps
	@echo ""
	@echo "$(YELLOW)── PM2 Processes (native ml-service dev) ──$(NC)"
	@pm2 list 2>/dev/null || echo "  PM2 not running or not installed"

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
