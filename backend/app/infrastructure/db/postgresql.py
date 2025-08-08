from sqlalchemy.ext.asyncio import AsyncEngine, AsyncSession, create_async_engine
from sqlalchemy.orm import sessionmaker
from sqlmodel import SQLModel


class PostgreSQLConnection:
    """PostgreSQL database connection manager."""

    def __init__(
        self,
        user: str,
        password: str,
        host: str,
        db: str,
        port: int = 5432,
    ):
        self.database_url = f"postgresql+asyncpg://{user}:{password}@{host}:{port}/{db}"
        self.engine: AsyncEngine | None = None
        self.async_session: sessionmaker | None = None

    async def connect(self) -> None:
        """Create database engine and session maker."""
        self.engine = create_async_engine(
            self.database_url,
            echo=False,
            future=True,
        )

        self.async_session = sessionmaker(
            self.engine,
            class_=AsyncSession,
            expire_on_commit=False,
        )

        # Create tables if they don't exist
        async with self.engine.begin() as conn:
            await conn.run_sync(SQLModel.metadata.create_all)

    async def close(self) -> None:
        """Close database connection."""
        if self.engine:
            await self.engine.dispose()

    async def get_session(self) -> AsyncSession:
        """Get a new database session."""
        if not self.async_session:
            await self.connect()

        async with self.async_session() as session:
            return session
