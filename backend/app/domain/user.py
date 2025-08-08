from pydantic import EmailStr
from sqlmodel import Field, SQLModel

from .mixin import IDMixin, TimeStampMixin


class User(SQLModel, IDMixin, TimeStampMixin, table=True):
    __tablename__ = "users"

    email: EmailStr = Field(nullable=False, unique=True)
    username: str = Field(nullable=False, unique=True)
    full_name: str | None = Field(default=None, nullable=True)
    is_active: bool = Field(default=True, nullable=False)
    is_superuser: bool = Field(default=False, nullable=False)
