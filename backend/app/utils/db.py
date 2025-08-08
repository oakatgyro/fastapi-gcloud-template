from fastapi import Request
from sqlalchemy.ext.asyncio import AsyncSession


async def get_db_session(request: Request) -> AsyncSession:
    """Get database session from request state."""
    db = request.app.state.write_db
    if not db.async_session:
        await db.connect()

    async with db.async_session() as session:
        yield session
