from datetime import UTC, datetime
from uuid import UUID, uuid4

from pydantic import BaseModel
from sqlmodel import Field


class IDMixin(BaseModel):
    id: UUID = Field(primary_key=True, default_factory=uuid4)


class TimeStampMixin(BaseModel):
    created_at: datetime = Field(default_factory=lambda: datetime.now(tz=UTC))
    updated_at: datetime = Field(
        default_factory=lambda: datetime.now(tz=UTC),
        nullable=False,
        sa_column_kwargs={"onupdate": lambda: datetime.now(tz=UTC)},
    )
