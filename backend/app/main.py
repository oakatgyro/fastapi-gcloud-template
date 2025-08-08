"""Main FastAPI application."""

from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .core.settings import get_settings
from .infrastructure.db.postgresql import PostgreSQLConnection


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    """Manage application lifespan - startup and shutdown events."""
    settings = get_settings()

    db = PostgreSQLConnection(
        user=settings.postgres_user,
        password=settings.postgres_password,
        host=settings.postgres_host,
        db=settings.postgres_db,
        port=settings.postgres_port,
    )

    # Store services in app state for access in routes
    app.state.write_db = db

    yield

    # Close PostgreSQL connection
    await db.close()


def create_app() -> FastAPI:
    """Create and configure a new FastAPI instance."""
    settings = get_settings()

    application = FastAPI(
        title="FastAPI GCloud Template",
        description="FastAPI template with Google Cloud deployment",
        version="0.0.1",
        lifespan=lifespan,
        root_path=settings.api_prefix,
    )

    # Configure CORS
    application.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # Routers --------------------------------------------------------------
    from app.api.routers.v1 import v1_router

    application.include_router(v1_router)

    @application.get("/healthz", tags=["health"])
    async def healthcheck() -> dict[str, str]:
        """Return service health status."""
        return {"status": "ok"}

    return application


app = create_app()
