# DOST VI Decision Support System - Infrastructure

---

## 📖 Overview

This repository serves as the central orchestration layer for the Decision Support System, integrating all services through Docker Compose and managing deployment configurations.

**Repository Purpose:**

- Orchestrates multi-service Docker Compose setup
- Manages service integration and networking
- Integrates frontend, backend, and ML service as Git submodules
- Handles environment-specific configurations
- Provides deployment automation via CI/CD

**Key Features:**

- Automated service orchestration
- Environment-based configuration
- Git submodule management
- Make-based workflow commands
- CI/CD deployment pipelines

---

## 🏗️ System Architecture

The Decision Support System consists of four main components:

| Service        | Technology | Port | Purpose                               |
| -------------- | ---------- | ---- | ------------------------------------- |
| **Frontend**   | Next.js    | 3000 | User interface and client application |
| **Backend**    | NestJS     | 4000 | REST API and business logic           |
| **ML Service** | FastAPI    | 8000 | Machine learning inference            |
| **Database**   | PostgreSQL | 5432 | Data persistence                      |

**Service Communication:**

- Frontend → Backend (REST API)
- Backend → ML Service (Internal REST API)
- Backend → Database (Prisma ORM)

---

## 📁 Project Structure

```
.
├── frontend/               # Next.js application (submodule)
├── backend/                # NestJS API service (submodule)
├── ml-service/             # FastAPI ML service (submodule)
├── docker-compose.yml      # Docker Compose configuration
├── Makefile                # Helpful automation commands
├── .env.example            # Environment variable template
├── .gitignore
├── .gitmodules
└── README.md
```

**Submodules:**

- Each service repository is managed as a Git submodule
- Submodules allow independent development while maintaining integration
- Updates to submodules are tracked in this repository

---

## 📋 Prerequisites

Before setting up the infrastructure, ensure you have:

- **Docker**: 20.x or higher
- **Docker Compose**: 2.x or higher
- **Git**: 2.x or higher
- **Make**: For using Makefile commands (optional but recommended)

---

## ⚙️ Environment Variables

This repository uses environment variables for configuration management.

### Setting Up Environment Variables

1. **Copy the template**

   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` with your values**

### Environment Variable Reference

```env
# Node Environment
NODE_ENV=production                    # Environment: development, production

# Frontend Configuration
FRONTEND_PORT=3000                     # Port for Next.js frontend

# Backend Configuration
BACKEND_PORT=4000                      # Port for NestJS backend
JWT_SECRET=your_jwt_secret_here        # JWT secret (min 32 characters)
JWT_REFRESH_SECRET=your_refresh_secret # JWT refresh secret (min 32 characters)

# Database Configuration
DB_PORT=5432                           # PostgreSQL port
DB_NAME=dost_dss_prod                  # Database name
DB_USER=dss_user                       # Database user
DB_PASSWORD=your_secure_password_here  # Database password (use strong password)

# ML Service Configuration
ML_SERVICE_PORT=8000                   # Port for FastAPI ML service
ML_SERVICE_AUTH_KEY=your_ml_auth_key   # Internal authentication key
```

### Security Best Practices

> ⚠️ **CRITICAL:** Never commit `.env` files to version control  
> ⚠️ Use strong, randomly generated secrets for production  
> ⚠️ Rotate secrets regularly  
> ⚠️ Use different secrets for each environment

---

## 🚀 Quick Start

### First Time Setup

1. **Clone the repository with submodules**

   ```bash
   git clone --recurse-submodules https://github.com/Refacto-SE/dost-vi-dss-infrastructure.git
   cd dost-vi-dss-infrastructure
   ```

   **Alternative:** If already cloned without submodules:

   ```bash
   git submodule update --init --recursive
   ```

2. **Run setup command**

   ```bash
   make setup
   ```

   This will:

   - Create `.env` from `.env.example`
   - Initialize all Git submodules
   - Prepare the environment

3. **Configure environment variables**

   ```bash
   # Edit .env with your actual values
   nano .env
   ```

4. **Start the services**

   ```bash
   make start
   ```

5. **Verify services are running**
   ```bash
   make ps
   ```

### Daily Development Workflow

```bash
# Start all services
make start

# View logs
make logs

# Check service status
make ps

# Restart specific service
docker-compose restart backend

# Stop all services
make stop
```

---

## 🛠️ Makefile Commands

Run `make help` to see all available commands.

### Core Commands

| Command        | Description                                      |
| -------------- | ------------------------------------------------ |
| `make setup`   | First-time setup (creates .env, init submodules) |
| `make start`   | Start all services in detached mode              |
| `make stop`    | Stop all running services                        |
| `make down`    | Stop and remove containers                       |
| `make restart` | Restart all services                             |
| `make logs`    | View logs from all services (follow mode)        |
| `make ps`      | Show status of all containers                    |
| `make build`   | Build all Docker images                          |
| `make update`  | Update all submodules to latest                  |
| `make clean`   | Stop and remove containers with volumes          |

### Usage Examples

```bash
# First time setup
make setup

# Start services
make start

# Watch logs
make logs

# Update submodules and restart
make update
make restart

# Clean everything and start fresh
make clean
make setup
make start
```

---

## 🐳 Docker Compose

### Starting Services

**Production Mode:**

```bash
docker-compose up -d
```

**With Build:**

```bash
docker-compose up -d --build
```

### Viewing Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend

# Last 100 lines
docker-compose logs --tail=100 -f
```

### Managing Services

```bash
# Restart specific service
docker-compose restart backend

# Stop specific service
docker-compose stop ml-service

# Remove containers
docker-compose down

# Remove containers and volumes
docker-compose down -v
```

---

## 🔄 Managing Submodules

### Updating Submodules

**Update all submodules to latest:**

```bash
make update
```

**Or manually:**

```bash
git submodule update --remote --merge
```

**After updating, restart services:**

```bash
make restart
```

### Working with Submodules

**Check submodule status:**

```bash
git submodule status
```

**Pull latest changes in a specific submodule:**

```bash
cd backend
git pull origin main
cd ..
git add backend
git commit -m "chore: update backend submodule"
```

**Important Notes:**

- Submodules point to specific commits
- Updating a submodule requires a commit in the infrastructure repo
- Always test after updating submodules

---

## 🚀 Deployment

### Deployment Strategy

This infrastructure repository orchestrates all services but does not have its own CI/CD pipeline. Instead:

- **Service-level CI/CD**: Each service repository (frontend, backend, ML service) has its own CI/CD pipeline
- **Infrastructure updates**: Changes to Docker Compose or orchestration are deployed manually
- **Service updates**: Handled by updating submodules to point to new commits

**Branching Strategy:**

- `staged` → Integration and testing branch
- `main` → Production-ready configuration

### Deployment Process

### Deployment Process

**Initial Deployment on Server:**

1. **Clone the repository**

   ```bash
   git clone --recurse-submodules https://github.com/yourorg/dost-vi-dss-infrastructure.git
   cd dost-vi-dss-infrastructure
   ```

2. **Set up environment**

   ```bash
   make setup
   # Edit .env with production values
   ```

3. **Start services**

   ```bash
   make start
   ```

4. **Verify deployment**
   ```bash
   make ps
   make logs
   ```

### Updating Services

When service repositories are updated:

1. **Update submodules to latest commits**

   ```bash
   make update
   ```

2. **Review changes**

   ```bash
   git status
   git diff
   ```

3. **Commit submodule updates**

   ```bash
   git add .
   git commit -m "chore: update services to latest versions"
   git push origin main
   ```

4. **On deployment server, pull and restart**
   ```bash
   git pull origin main
   git submodule update --init --recursive
   make restart
   ```

### Future CI/CD Considerations

Currently, each service repository has its own CI/CD pipeline:

- **Frontend**: Builds and tests on every push
- **Backend**: Runs tests, linting, and Docker builds
- **ML Service**: Validates code quality and builds

**Potential infrastructure CI/CD additions:**

- Automated deployment on submodule updates
- Infrastructure validation tests
- Multi-environment deployment automation
- Health check verification after deployment

These can be added as the project evolves and deployment needs grow.

---

## 🔧 Troubleshooting

### Submodules Not Initialized

**Problem:** Submodule directories are empty

**Solution:**

```bash
git submodule update --init --recursive
```

### Port Conflicts

**Problem:** Port already in use

**Solution:**

1. Edit `.env` and change the conflicting port numbers
2. Restart services: `make restart`

### Database Connection Issues

**Problem:** Backend cannot connect to database

**Solution:**

1. Verify database is running: `make ps`
2. Check database credentials in `.env`
3. Restart backend: `docker-compose restart backend`
4. Check logs: `docker-compose logs backend`

### Container Build Failures

**Problem:** Docker build fails

**Solution:**

```bash
# Clean everything
make clean

# Rebuild from scratch
make build
make start
```

### Submodule Update Conflicts

**Problem:** Merge conflicts when updating submodules

**Solution:**

```bash
cd <submodule-directory>
git fetch origin
git reset --hard origin/main
cd ..
git add <submodule-directory>
git commit -m "chore: resolve submodule conflicts"
```

### Clean Slate

**Problem:** Everything is broken

**Solution:**

```bash
# Nuclear option - removes everything
make clean
make setup
make start
```

---


## 🤝 Contributing

### Adding New Services

1. Add service configuration to `docker-compose.yml`
2. Update `.env.example` with new environment variables
3. Update this README with service documentation
4. Test locally before committing
5. Update CI/CD workflows if needed

### Modifying Docker Compose

1. Test changes locally with `make build && make start`
2. Verify all services start correctly with `make ps`
3. Check logs with `make logs`
4. Document changes in this README
5. Update `.env.example` if new variables are needed

### Deployment Changes

1. Test in staging environment first
2. Verify all secrets are configured correctly
3. Monitor deployment logs
4. Perform post-deployment verification
5. Document any new deployment steps

---

## 📞 Support

For issues related to:

- **Infrastructure setup:** Open an issue in this repository
- **Frontend issues:** Open an issue in the frontend repository
- **Backend issues:** Open an issue in the backend repository
- **ML Service issues:** Open an issue in the ml-service repository

---

## 📝 Notes

- This repository coordinates multiple services via submodules
- Always update submodules after pulling changes
- Test deployments in staging before production
- Keep environment variables secure and never commit them
- Monitor service health regularly in production
