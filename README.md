# FastAPI Google Cloud Template

A production-ready FastAPI template with Google Cloud deployment using clean architecture principles.

## Features

- **Clean Architecture**: Domain-driven design with clear separation of concerns
- **FastAPI**: Modern, fast web framework for building APIs
- **SQLAlchemy + Alembic**: Async database operations with migrations
- **Docker**: Multi-stage builds with uv for dependency management
- **Google Cloud Infrastructure**:
  - Cloud Run for serverless deployment
  - Artifact Registry for container storage
  - Secret Manager for secure configuration
  - Cloud Deploy for CI/CD pipeline
- **Terraform**: Infrastructure as Code for all GCP resources

## Project Structure

```
.
├── backend/                 # Backend API application
│   ├── app/                # Application code
│   │   ├── api/            # API endpoints and routers
│   │   ├── core/           # Core configuration
│   │   ├── domain/         # Domain models and business logic
│   │   ├── infrastructure/ # External services (database, etc.)
│   │   ├── repository/     # Data access layer
│   │   └── utils/          # Utility functions
│   ├── migrations/         # Alembic database migrations
│   ├── tests/              # Test files
│   ├── Dockerfile          # Production Docker configuration
│   └── compose.local.yml   # Local development setup
│
└── infra/                  # Infrastructure configuration
    ├── modules/            # Terraform modules
    │   ├── artifact_registry/
    │   ├── cloud_deploy/
    │   ├── cloudrun/
    │   └── secret_manager/
    └── envs/               # Environment configurations
        └── dev/            # Development environment

```

## Quick Start

### Prerequisites

- Python 3.11+
- Docker and Docker Compose
- Terraform (for GCP deployment)
- Google Cloud SDK (for GCP deployment)
- uv (Python package manager)

### Local Development

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd fastapi-gcloud-template
   ```

2. **Start the local environment**
   ```bash
   cd backend
   docker-compose -f compose.local.yml up -d
   ```

3. **Access the API**
   - API: http://localhost:8000
   - Swagger Docs: http://localhost:8000/docs
   - ReDoc: http://localhost:8000/redoc

4. **Run database migrations**
   ```bash
   docker-compose -f compose.local.yml exec backend alembic upgrade head
   ```

### API Endpoints

The template includes a basic User CRUD API:

- `POST /api/v1/users/` - Create a new user
- `GET /api/v1/users/{user_id}` - Get user by ID
- `GET /api/v1/users/by-email/{email}` - Get user by email
- `GET /api/v1/users/by-username/{username}` - Get user by username
- `PATCH /api/v1/users/{user_id}` - Update user
- `DELETE /api/v1/users/{user_id}` - Delete user
- `GET /healthz` - Health check endpoint

## Deployment to Google Cloud

### Setup

1. **Configure GCP Project**
   ```bash
   export PROJECT_ID="your-gcp-project-id"
   gcloud config set project $PROJECT_ID
   ```

2. **Enable required APIs**
   ```bash
   gcloud services enable \
     run.googleapis.com \
     artifactregistry.googleapis.com \
     secretmanager.googleapis.com \
     clouddeploy.googleapis.com \
     cloudbuild.googleapis.com
   ```

3. **Configure Terraform**
   ```bash
   cd infra/envs/dev
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your project details
   ```

4. **Deploy Infrastructure**
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

5. **Build and Push Docker Image**
   ```bash
   cd backend

   # Configure Docker for Artifact Registry
   gcloud auth configure-docker ${REGION}-docker.pkg.dev

   # Build and push image
   docker build -t ${REGION}-docker.pkg.dev/${PROJECT_ID}/fastapi-app-dev/fastapi-app:latest .
   docker push ${REGION}-docker.pkg.dev/${PROJECT_ID}/fastapi-app-dev/fastapi-app:latest
   ```

6. **Deploy to Cloud Run**
   ```bash
   gcloud run deploy fastapi-app-dev \
     --image ${REGION}-docker.pkg.dev/${PROJECT_ID}/fastapi-app-dev/fastapi-app:latest \
     --region ${REGION}
   ```

## Development

### Running Tests

```bash
cd backend
uv run pytest
```

### Database Migrations

Create a new migration:
```bash
cd backend
alembic revision --autogenerate -m "Description of changes"
```

Apply migrations:
```bash
alembic upgrade head
```

### Code Quality

Run linting:
```bash
cd backend
uv run ruff check .
```

Format code:
```bash
uv run ruff format .
```

## Environment Variables

### Backend Configuration

- `ENV` - Environment (development/staging/production)
- `LOG_LEVEL` - Logging level
- `POSTGRES_USER` - PostgreSQL username
- `POSTGRES_PASSWORD` - PostgreSQL password
- `POSTGRES_HOST` - PostgreSQL host
- `POSTGRES_DB` - PostgreSQL database name
- `POSTGRES_PORT` - PostgreSQL port
- `GOOGLE_CLOUD_PROJECT` - GCP project ID
- `GOOGLE_CLOUD_LOCATION` - GCP location/region

## Architecture

This template follows clean architecture principles:

1. **Domain Layer** (`app/domain/`)
   - Contains business entities and domain logic
   - Independent of external frameworks

2. **Repository Layer** (`app/repository/`)
   - Abstract interfaces for data access
   - Concrete implementations for different data sources

3. **API Layer** (`app/api/`)
   - FastAPI routers and request/response models
   - Handles HTTP concerns

4. **Infrastructure Layer** (`app/infrastructure/`)
   - External service integrations
   - Database connections and configurations
