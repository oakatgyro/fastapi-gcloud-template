from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(extra="ignore")

    # Environment
    env: str = "development"
    log_level: str = "INFO"

    # Database
    postgres_user: str = "postgres"
    postgres_password: str = "postgres"  # noqa: S105
    postgres_host: str = "localhost"
    postgres_db: str = "app_db"
    postgres_port: int = 5432

    # API
    api_prefix: str = "/api"
    api_version: str = "v1"

    # CORS
    cors_origins: list[str] = ["*"]

    # Optional: Google Cloud settings for production
    google_cloud_project: str = ""
    google_cloud_location: str = "us-central1"


@lru_cache
def get_settings() -> Settings:
    return Settings()
