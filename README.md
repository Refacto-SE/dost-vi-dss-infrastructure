# DOST VI Decision Support System — Infrastructure

---

## 📖 Overview

Central orchestration layer for the DOST VI Decision Support System. Manages all services through Docker Compose using a layered compose file strategy that supports both local Mac/Windows development and self-hosted production deployment.

**Repository Purpose:**
- Orchestrates a multi-service Docker Compose stack
- Manages local development vs. production deployment profiles
- Integrates frontend, backend, and ML service as Git submodules
- Handles environment-specific configurations

**Key Features:**
- Layered Docker Compose design (base + environment overlay)
- Native Ollama on Mac/Windows for fast local LLM inference
- **Hybrid macOS production mode**: ml-service + Ollama run natively on Apple Silicon for GPU-accelerated inference
- Fully containerized Ollama for production server deployment
- GPU passthrough support via NVIDIA Container Toolkit
- Make-based workflow commands for both dev and prod

---

## 🏗️ System Architecture

| Service        | Technology | Purpose                                          |
| -------------- | ---------- | ------------------------------------------------ |
| **Frontend**   | Next.js    | User interface and client application            |
| **Backend**    | NestJS     | REST API and business logic                      |
| **ML Service** | FastAPI    | Machine learning inference + LLM orchestration  |
| **Database**   | PostgreSQL | Data persistence                                 |
| **Ollama**     | Ollama     | Local LLM runtime (prod only — see dev notes)   |

**Service Communication:**
```
Browser → Frontend (Next.js) → Backend (NestJS) → Database (PostgreSQL)
                                      ↓
                              ML Service (FastAPI)
                                      ↓
                              Ollama  (LLM inference)
```

**Internal ports** (not exposed to host in production):
- `db` — accessed only by backend via Docker network
- `ml-service` — accessed only by backend via Docker network
- `ollama` — accessed only by ml-service via Docker network

---

## 📁 Project Structure

```
.
├── frontend/                 # Next.js application (git submodule)
├── backend/                  # NestJS API service (git submodule)
├── ml-service/               # FastAPI ML service (git submodule)
│
├── docker-compose.yml        # Base: shared services (no Ollama)
├── docker-compose.dev.yml    # Dev overlay: native Ollama on Mac/Windows host
├── docker-compose.prod.yml   # Prod overlay: containerized Ollama
├── docker-compose.gpu.yml    # GPU overlay: NVIDIA passthrough for Ollama
├── docker-compose.mac.yml    # macOS overlay: hybrid native ml-service + Ollama
│
├── Makefile                  # Workflow shortcuts
├── .env.example              # Environment variable template
├── .gitignore
├── .gitmodules
└── README.md
```

**Compose File Strategy:**

Each environment is a combination of the base file + one overlay:

| Environment | Compose Files Used |
| ----------- | ------------------ |
| macOS / Windows dev | `docker-compose.yml` + `docker-compose.dev.yml` |
| Prod CPU          | `docker-compose.yml` + `docker-compose.prod.yml` |
| Prod GPU          | `docker-compose.yml` + `docker-compose.prod.yml` + `docker-compose.gpu.yml` |
| **macOS Native Prod (Apple Silicon)** | `docker-compose.yml` + `docker-compose.mac.yml` |

---

## 📋 Prerequisites

### All Environments
- **Docker Desktop** (Mac/Windows) or **Docker Engine + Docker Compose plugin** (Linux)
- **Git** 2.x or higher
- **Make** (optional but strongly recommended)

### Development (Mac/Windows)
- **Ollama** installed natively:
  - macOS: `brew install ollama`
  - Windows: Download installer from [ollama.com](https://ollama.com)

### macOS Native Production (Apple Silicon Mac Mini)
- **Ollama** Mac app from [ollama.com](https://ollama.com) (runs in Menu Bar)
- **Tesseract OCR**: `brew install tesseract` (required for scanned PDF fallback)
- **Node.js** + **NPM** (for PM2 process manager)
- **PM2**: `npm install -g pm2`
- **Python 3.12+** + **Poetry**: `brew install python@3.12` + `curl -sSL https://install.python-poetry.org | python3.12 -`

### Production (client server)
- **Docker Engine** 20.x or higher
- **Docker Compose** plugin 2.x or higher
- **NVIDIA drivers** + **NVIDIA Container Toolkit** (for GPU-accelerated Ollama)

---

## ⚙️ Environment Variables

### Setup

```bash
cp .env.example .env
# Edit .env — fill in every variable marked with ⚠️ CHANGE
```

### Reference

```env
# ── Frontend ──────────────────────────────────────────────────────
# ⚠️ CHANGE for prod: set to actual server domain
NEXT_PUBLIC_API_URL=http://localhost:4000/api/v1   # baked into bundle at build time

# ── Backend ───────────────────────────────────────────────────────
JWT_ACCESS_SECRET=...          # ⚠️ CHANGE — openssl rand -hex 64
JWT_REFRESH_SECRET=...         # ⚠️ CHANGE — openssl rand -hex 64
API_URL=http://localhost:4000  # ⚠️ CHANGE for prod
CORS_ORIGIN=http://localhost:3000  # ⚠️ CHANGE for prod

# ── Database ──────────────────────────────────────────────────────
DB_PASSWORD=...                # ⚠️ CHANGE — openssl rand -base64 32

ML_SERVICE_AUTH_KEY=...        # ⚠️ CHANGE — openssl rand -hex 64

# ── Initial Admin Bootstrap ───────────────────────────────────────
INIT_ADMIN_EMAIL=...           # ⚠️ CHANGE — account will be created on start
INIT_ADMIN_NAME=Admin User
INIT_ADMIN_OFFICE=DOST Region VI
INIT_ADMIN_POSITION=System Administrator

# ── Ollama ────────────────────────────────────────────────────────
# Prod: keep as-is (points to containerized Ollama)
# Dev:  docker-compose.dev.yml overrides this automatically
OLLAMA_BASE_URL=http://ollama:11434
OLLAMA_MODEL=gemma4:e4b
OLLAMA_TIMEOUT=300.0
```

> **Security:** Never commit `.env` to version control. Generate unique secrets for production using `openssl rand -hex 64`.

---

## 🚀 Quick Start

### First-Time Setup (all environments)

```bash
# 1. Clone with submodules
git clone --recurse-submodules https://github.com/Refacto-SE/dost-vi-dss-infrastructure.git
cd dost-vi-dss-infrastructure

# 2. Create .env and initialize submodules
make setup

# 3. Edit .env with your values
nano .env
```

---

## 💻 Development (Mac/Windows)

> **Why native Ollama?** Docker Desktop (macOS/Windows) often has complex or limited GPU passthrough. Native Ollama uses your hardware directly (Apple Silicon Metal on macOS, NVIDIA/AMD on Windows) — inference is 10–50× faster than CPU-only inside Docker.

### What runs where in dev mode

| Service | Where |
| ------- | ----- |
| frontend, backend, ml-service, db | Docker containers |
| Ollama | **Native on Host** (Mac/Windows) |

### One-time Ollama setup

1.  **Install Ollama**:
    - **Mac**: `brew install ollama`
    - **Windows**: Download and run the installer from [ollama.com](https://ollama.com)
2.  **Start the daemon**:
    - **Mac**: Run `ollama serve` in a terminal or use the Menu Bar app.
    - **Windows**: Launch the Ollama application.
3.  **Pull the model** (one-time, ~2 GB):
    ```bash
    ollama pull gemma4:e4b
    ```

Or see guided steps:
```bash
make dev-ollama
```

### Start the dev stack

```bash
# Ensure ollama serve is running, then:
make dev
```

Services will be available at:
- **Frontend** → http://localhost:3000
- **Backend API** → http://localhost:4000
- **ML Swagger UI** → http://localhost:8000/docs
- **Database** → localhost:5432 (for TablePlus, DBeaver, etc.)

### Dev commands

```bash
make dev          # Start dev stack
make dev-logs     # Follow logs
make dev-ps       # Container status
make dev-down     # Stop and remove dev containers
make dev-ollama   # Show native Ollama setup instructions
```

---

## 🍎 macOS Native Production (Apple Silicon Mac Mini)

> **Why this mode?** Docker on macOS runs inside a Linux VM, which blocks access to the Apple Silicon GPU. Running Ollama and the ml-service natively bypasses Docker entirely and plugs directly into the GPU via **Metal Performance Shaders (MPS)** — inference is 10–50× faster than CPU-only Docker.

### What runs where

| Service | Where | GPU access |
| ------- | ----- | ---------- |
| frontend, backend, db | Docker containers | N/A |
| **ml-service** | **Native macOS (PM2)** | ✅ MPS (BERT embeddings) |
| **Ollama** | **Native macOS (Menu Bar app)** | ✅ Metal (LLM inference) |

### One-time setup

```bash
# Print the guided setup checklist:
make mac-setup

# Manually follow the steps:
# a) Install Ollama from https://ollama.com (Menu Bar app)
# b) Pull the model (one-time, ~9 GB)
ollama pull gemma4:e4b
# c) Install PM2
npm install -g pm2
# d) Install Tesseract OCR (for scanned PDF handling)
brew install tesseract
# e) Install Python 3.12 + Poetry and ml-service deps
brew install python@3.12
curl -sSL https://install.python-poetry.org | python3.12 -
cd ml-service && poetry env use python3.12 && poetry install --with ml && cd ..

# f) Set your Mac Mini's LAN IP in .env before building:
#    NEXT_PUBLIC_API_URL=http://192.168.x.x:4000/api/v1
#    API_URL=http://192.168.x.x:4000
#    CORS_ORIGIN=http://192.168.x.x:3000

# g) Build Docker images for the mac stack (one-time, or after code changes)
make mac-build
```

### Start the production stack

```bash
# Open the Ollama app from /Applications first, then:
make mac-prod
```

`make mac-prod` automatically:
- ✅ Verifies Ollama is running (preflight check — fails fast if forgotten)
- ✅ Loads all variables from root `.env`
- ✅ Overrides `OLLAMA_BASE_URL=http://localhost:11434` (native, not Docker network)
- ✅ Overrides `BERT_DEVICE=mps` (Apple Silicon GPU for BERT embeddings)
- ✅ Starts the ml-service natively via PM2
- ✅ Starts frontend, backend, and DB in Docker

Services will be available at:
- **Frontend** → http://\<mac-mini-ip\>:3000
- **Backend API** → http://\<mac-mini-ip\>:4000
- **ML Swagger UI** → http://localhost:8000/docs (native process)

### macOS native production commands

```bash
make mac-build      # Build Docker images (run after code changes)
make mac-prod       # Start full stack (Ollama preflight + PM2 + Docker)
make mac-stop       # Stop containers + pause PM2 process
make mac-down       # Remove containers + delete PM2 process
make mac-restart    # Restart containers + PM2
make mac-logs       # Follow Docker container logs
make mac-ps         # Show container status + PM2 process list

# ml-service specific (PM2):
pm2 logs dss-ml-service      # Live ml-service logs
pm2 status                   # All PM2 processes
pm2 startup                  # Enable PM2 auto-start on Mac reboot
```

### Enable auto-start on reboot

To keep the stack running across Mac Mini restarts:

```bash
# 1. Configure PM2 to launch at login
pm2 startup
# (follow the launchctl command it prints)

# 2. Save current PM2 process list
pm2 save

# 3. Add Ollama to macOS Login Items:
#    System Settings → General → Login Items → add Ollama

# 4. Docker Desktop auto-start:
#    Docker Desktop → Settings → General → "Start Docker Desktop when you sign in"
```

---

## 🚢 Production Deployment (Self-Hosted)

All services — including Ollama — run as Docker containers. The IT team handles domain, firewall, and SSL configuration.

### Server Preparation Checklist

- [ ] Docker Engine 20+ and Docker Compose plugin installed
- [ ] NVIDIA drivers installed (if using GPU)
- [ ] NVIDIA Container Toolkit installed and configured:
  ```bash
  sudo apt-get install -y nvidia-container-toolkit
  sudo nvidia-ctk runtime configure --runtime=docker
  sudo systemctl restart docker
  # Verify:
  docker run --gpus all ubuntu nvidia-smi
  ```
- [ ] Repository cloned with submodules
- [ ] `.env` created from `.env.example` with all production values set
- [ ] Firewall configured (see Port Exposure below)
- [ ] Reverse proxy (nginx / Caddy / Traefik) configured for HTTPS

### Deployment Procedure

```bash
# 1. Clone
git clone --recurse-submodules https://github.com/Refacto-SE/dost-vi-dss-infrastructure.git
cd dost-vi-dss-infrastructure

# 2. Configure environment
cp .env.example .env
# Edit .env — set all ⚠️ CHANGE variables to production values
# Especially: NEXT_PUBLIC_API_URL, API_URL, CORS_ORIGIN, all secrets

# 3. Build and start (GPU server)
make rebuild-server    # updates submodules + builds images
make start-server      # starts full GPU-enabled stack

# 4. Verify
make ps
make logs
docker compose -f docker-compose.yml -f docker-compose.prod.yml exec ollama ollama list
```

### Production commands

```bash
make start           # Start (CPU-only Ollama)
make start-server    # Start (GPU-accelerated Ollama) ← use on client server
make stop            # Stop services (preserve containers)
make down            # Stop and remove containers
make restart         # Restart all services
make logs            # Follow logs
make ps              # Container status
make rebuild-server  # Update submodules + rebuild images (no startup)
make rebuild-server-up  # rebuild + start-server in one command
make clean           # ⚠️ Remove containers AND volumes (data loss!)
```

### 🌐 Networking & Accessibility

To make the system reachable to other users in the organization, follow these rules:

#### 1. Port Exposure
The stack exposes two main ports to the server's host machine. Ensure the server's firewall allows incoming traffic on these:

| Service | Container Port | Host Port | Accessibility |
| :--- | :--- | :--- | :--- |
| **Frontend** | 3000 | **3000** | Exposed to users (via proxy) |
| **Backend** | 4000 | **4000** | Exposed to users (via proxy) |
| **Database** | 5432 | None | Internal only |
| **ML Service** | 8000 | None | Internal only |
| **Ollama** | 11434 | None | Internal only |

#### 2. The Remote Access Rule (IMPORTANT)
`NEXT_PUBLIC_API_URL` is baked into the frontend bundle at **build time**. 

- **If you use `localhost:4000`**: Other users WON'T be able to use the system because their browser will try to hit the backend on their own local machine.
- **The Correct Way**: Before running `make rebuild-server-up` on the server, update your `.env` to use the server's actual IP or Domain:
  ```env
  # Example for a server at 192.168.1.50
  NEXT_PUBLIC_API_URL=http://192.168.1.50:4000/api/v1
  API_URL=http://192.168.1.50:4000
  CORS_ORIGIN=http://192.168.1.50:3000
  ```

#### 3. For the ICT Team
We recommend setting up a Reverse Proxy (Nginx, Caddy, or Traefik) to map ports 80/443 to Docker ports 3000/4000. This avoids users needing to type port numbers and enables HTTPS/SSL.

### Changing the LLM Model

```bash
# 1. Update OLLAMA_MODEL in .env
# 2. Pull the new model into the container
make ollama-pull
# 3. Restart ml-service to pick up the new model
docker compose -f docker-compose.yml -f docker-compose.prod.yml restart ml-service
```

No code changes are required.

---

## 🛠️ Makefile Reference

Run `make help` to see all commands.

| Command | Description |
| ------- | ----------- |
| `make setup` | First-time setup (creates .env, inits submodules) |
| **Development** | |
| `make dev` | Start dev stack (native Ollama required) |
| `make dev-build` | Build dev images |
| `make dev-down` | Stop and remove dev containers |
| `make dev-logs` | Follow dev logs |
| `make dev-ps` | Dev container status |
| `make dev-ollama` | Show native Ollama setup guide |
| **macOS Native Production** | |
| `make mac-setup` | Print one-time native dependency setup guide |
| `make mac-build` | Build Docker images for mac stack |
| `make mac-prod` | Start mac stack (Ollama preflight + PM2 + Docker) |
| `make mac-stop` | Stop containers + pause PM2 |
| `make mac-down` | Remove containers + delete PM2 process |
| `make mac-restart` | Restart containers + PM2 |
| `make mac-logs` | Follow Docker container logs |
| `make mac-ps` | Container status + PM2 process list |
| **Production (containerized)** | |
| `make start` | Start prod stack (CPU Ollama) |
| `make start-server` | Start prod stack (GPU Ollama) ← use on client server |
| `make stop` | Stop prod services |
| `make down` | Remove prod containers |
| `make restart` | Restart prod services |
| `make logs` | Follow prod logs |
| `make ps` | Prod container status |
| **Build & Update** | |
| `make build` | Build prod images |
| `make rebuild` | Update submodules + rebuild prod images |
| `make rebuild-server` | Update submodules + rebuild GPU images |
| `make rebuild-up` | `rebuild` + `start` |
| `make rebuild-server-up` | `rebuild-server` + `start-server` |
| `make update` | Update all submodules |
| **Maintenance** | |
| `make ollama-pull` | Pull OLLAMA_MODEL into prod Ollama container |
| `make clean` | ⚠️ Remove all containers + volumes |

---

## 🔄 Managing Submodules

### Update all submodules to latest

```bash
make update
# Review changes, then restart
make restart
```

### Update manually

```bash
git submodule update --remote --merge
git add .
git commit -m "chore: update submodules"
```

### Making changes inside a submodule

```bash
# Navigate into the submodule
cd backend

# Make changes, commit inside that repo
git add .
git commit -m "feat: ..."
git push origin feat/session-timeout-management

# Come back and record the new pointer in the infra repo
cd ..
git add backend
git commit -m "chore: update backend submodule"
```

> **Note:** Changes to `backend/Dockerfile`, `frontend/Dockerfile`, `frontend/next.config.ts`, and `ml-service/Dockerfile` are inside submodules and must be committed from within those directories before they are visible in the infrastructure repo.

---

## 🔧 Troubleshooting

### Submodules not initialized

```bash
git submodule update --init --recursive
```

### Port conflicts

Edit `.env` and change the conflicting port numbers, then restart:
```bash
make restart
```

### Frontend shows wrong API URL / CORS errors

`NEXT_PUBLIC_API_URL` is baked into the JS bundle at build time. If you changed it, you must **rebuild the frontend image**:
```bash
make rebuild
make start-server
```

### Ollama model not found (production)

```bash
# Check if model is loaded
docker compose -f docker-compose.yml -f docker-compose.prod.yml exec ollama ollama list

# Re-pull if missing
make ollama-pull
```

### ML service fails to start in production

The ml-service waits for `ollama-init` to complete. If `ollama-init` fails, check:
```bash
docker compose -f docker-compose.yml -f docker-compose.prod.yml logs ollama-init
```

### GPU not detected (production server)

```bash
# Verify NVIDIA runtime is configured
docker run --gpus all ubuntu nvidia-smi

# If that fails, reconfigure:
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```

### ml-service won't start on macOS native (`make mac-prod`)

```bash
# Check if Poetry env is healthy
cd ml-service && poetry env info

# Check ml-service logs
pm2 logs dss-ml-service --lines 50

# Verify Ollama is reachable locally
curl http://localhost:11434/api/tags

# Restart just the ml-service
pm2 restart dss-ml-service

# Full restart
make mac-restart
```

### PM2 process keeps restarting / crashes

```bash
# Check detailed error
pm2 logs dss-ml-service --err --lines 100

# Verify Poetry dependencies are installed
cd ml-service && poetry install --with ml

# Make sure Ollama model is pulled
ollama list   # should show gemma4:e4b (or your configured model)
```

### Ollama preflight fails in `make mac-prod`

Ollama is not running. Open the **Ollama app** from `/Applications` (it lives in the Menu Bar — look for the llama icon). Then re-run `make mac-prod`.

### trained_models bind mount permission error (Linux server)

The ml-service process runs as UID 1000. If the host directory is owned by a different user:
```bash
chmod -R a+rX ./ml-service/trained_models
```

### Database connection errors

```bash
make ps              # Check db is healthy
make logs            # Check backend logs
docker compose -f docker-compose.yml -f docker-compose.prod.yml restart backend
```

### Clean slate

```bash
make clean           # ⚠️ Removes containers AND volumes (data loss)
make setup
make start-server
```

---

## 🚀 Deployment Checklist

### macOS Native (Apple Silicon Mac Mini)

- [ ] Ollama app installed from https://ollama.com
- [ ] Ollama model pulled: `ollama pull gemma4:e4b`
- [ ] PM2 installed: `npm install -g pm2`
- [ ] Tesseract OCR installed: `brew install tesseract`
- [ ] Python 3.12 + Poetry installed
- [ ] ml-service deps installed: `cd ml-service && poetry env use python3.12 && poetry install --with ml`
- [ ] `.env` created from `.env.example`, all ⚠️ CHANGE variables updated
- [ ] `NEXT_PUBLIC_API_URL`, `API_URL`, `CORS_ORIGIN` set to Mac Mini's LAN IP
- [ ] Docker images built: `make mac-build`
- [ ] Stack started: `make mac-prod` (Ollama must be open first)
- [ ] Services healthy: `make mac-ps`
- [ ] PM2 auto-start on reboot: `pm2 startup && pm2 save`
- [ ] Ollama added to Login Items (System Settings → General → Login Items)
- [ ] Docker Desktop set to start on login
- [ ] Reverse proxy configured (nginx/Caddy) for HTTPS on ports 3000 + 4000
- [ ] Firewall rules set (only 80/443 or 3000/4000 public-facing)
- [ ] Database backup schedule configured

### Linux Server (containerized, NVIDIA GPU)

- [ ] Docker Engine 20+ installed
- [ ] Docker Compose plugin 2+ installed
- [ ] NVIDIA drivers + Container Toolkit installed and verified (`docker run --gpus all ubuntu nvidia-smi`)
- [ ] Repository cloned: `git clone --recurse-submodules <repo-url>`
- [ ] `.env` created from `.env.example`
- [ ] All ⚠️ CHANGE variables updated (especially `NEXT_PUBLIC_API_URL`, `CORS_ORIGIN`, all secrets)
- [ ] Images built: `make rebuild-server`
- [ ] Stack started: `make start-server`
- [ ] Services healthy: `make ps`
- [ ] Model loaded: `docker compose -f docker-compose.yml -f docker-compose.prod.yml exec ollama ollama list`
- [ ] Reverse proxy configured (nginx/Caddy) for HTTPS on ports 3000 + 4000
- [ ] Firewall rules set (only 80/443 or 3000/4000 public-facing)
- [ ] Database backup schedule configured (cronjob + `pg_dump`)

---

## 📞 Support

- **Infrastructure issues** → open an issue in this repository
- **Frontend issues** → open an issue in the frontend repository
- **Backend issues** → open an issue in the backend repository
- **ML Service issues** → open an issue in the ml-service repository

---

## 📝 Notes

- Always update submodules after pulling changes: `make update`
- `NEXT_PUBLIC_API_URL` must be rebuilt into the image when changed — it cannot be updated at runtime
- Never commit `.env` — it contains real secrets
- On first production boot, model download may take several minutes depending on server bandwidth
- The ML service falls back to rule-based summaries if Ollama is unavailable — the app continues operating during LLM maintenance
