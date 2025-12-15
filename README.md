# DOST VI Decision Support System's Infrastructure

Infrastructure and orchestration repo for DOST VI DSS project. Manages Docker Compose setup and integrates frontend, backend, and ML service repos as submodules for seamless local and production deployment.

## Architecture

- **Frontend**: Next.js (Port 3000)
- **Backend**: NestJS (Port 4000)
- **ML Service**: FastAPI (Port 8000)
- **Database**: PostgreSQL 15 (Port 5432)

## Quick Start

### First Time Setup
```bash
# Clone with submodules
git clone --recurse-submodules https://github.com/yourorg/my-app-infrastructure.git
cd my-app-infrastructure

# Or if already cloned
make clone

# Setup development environment
make setup

# Start development
make dev
```

### Daily Development
```bash
# Start all services
make start

# View logs
make logs

# Restart services
make restart

# Stop all services
make down
```

## Available Commands

Run `make help` to see all available commands.

### Common Commands

- `make dev` - Start development environment
- `make prod` - Start production environment
- `make logs` - View all logs
- `make ps` - Show running containers
- `make clean` - Clean up everything

## Updating Submodules
```bash
# Update all submodules to latest
make update

# Or manually
git submodule update --remote --merge
```

## CI/CD

### Branches

- `develop` → Deploys to development environment
- `main` → Deploys to production environment

### Required Secrets

Set these in GitHub repository settings:

**Development:**
- `DEV_SERVER_HOST`
- `DEV_SERVER_USER`
- `DEV_SERVER_SSH_KEY`
- `DEV_API_URL`
- `DEV_JWT_SECRET`
- `DEV_DB_NAME`, `DEV_DB_USER`, `DEV_DB_PASSWORD`

**Production:**
- `PROD_SERVER_HOST`
- `PROD_SERVER_USER`
- `PROD_SERVER_SSH_KEY`
- `PROD_API_URL`
- `PROD_JWT_SECRET`
- `PROD_DB_NAME`, `PROD_DB_USER`, `PROD_DB_PASSWORD`

## Project Structure
```
.
├── .github/
│   └── workflows/          # CI/CD pipelines
├── frontend/               # Next.js submodule
├── backend/                # NestJS submodule
├── ml-service/             # FastAPI submodule
├── docker-compose.yml      # Base configuration
├── docker-compose.dev.yml  # Development overrides
├── docker-compose.prod.yml # Production overrides
├── Makefile               # Helpful commands
└── README.md
```

## Troubleshooting

### Submodules not initialized
```bash
git submodule update --init --recursive
```

### Port conflicts
Edit `.env` and change the port numbers.

### Clean slate
```bash
make clean
```