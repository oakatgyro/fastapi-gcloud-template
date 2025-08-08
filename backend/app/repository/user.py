from abc import ABCMeta, abstractmethod

from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import select

from app.domain.user import User
from app.utils.db import get_db_session


class UserRepository(metaclass=ABCMeta):
    """Abstract interface for user operations"""

    @abstractmethod
    async def create(
        self, email: str, username: str, full_name: str | None = None
    ) -> User:
        """
        Create a new user

        Args:
            email: User's email address
            username: User's username
            full_name: User's full name (optional)

        Returns:
            User: The created user

        Raises:
            ValueError: If user already exists
        """
        pass

    @abstractmethod
    async def get_by_email(self, email: str) -> User | None:
        """
        Get user by email

        Args:
            email: User's email address

        Returns:
            Optional[User]: The user if found, None otherwise
        """
        pass

    @abstractmethod
    async def get_by_username(self, username: str) -> User | None:
        """
        Get user by username

        Args:
            username: User's username

        Returns:
            Optional[User]: The user if found, None otherwise
        """
        pass

    @abstractmethod
    async def get_by_id(self, user_id: str) -> User | None:
        """
        Get user by ID

        Args:
            user_id: User's ID

        Returns:
            Optional[User]: The user if found, None otherwise
        """
        pass

    @abstractmethod
    async def update(self, user: User) -> User:
        """
        Update user

        Args:
            user: User object with updated data

        Returns:
            User: The updated user
        """
        pass

    @abstractmethod
    async def delete(self, user_id: str) -> bool:
        """
        Delete user

        Args:
            user_id: User's ID

        Returns:
            bool: True if deleted, False otherwise
        """
        pass


class UserRepositoryImpl(UserRepository):
    """PostgreSQL implementation of UserRepository"""

    def __init__(
        self,
        session: AsyncSession = Depends(get_db_session),
    ):
        self.session = session

    async def create(
        self, email: str, username: str, full_name: str | None = None
    ) -> User:
        """Create a new user in PostgreSQL"""
        # Check if user already exists
        existing_user = await self.get_by_email(email)
        if existing_user:
            raise ValueError(f"User with email {email} already exists")

        existing_user = await self.get_by_username(username)
        if existing_user:
            raise ValueError(f"User with username {username} already exists")

        # Create new user
        user = User(
            email=email,
            username=username,
            full_name=full_name,
        )

        self.session.add(user)
        await self.session.commit()
        await self.session.refresh(user)

        return user

    async def get_by_email(self, email: str) -> User | None:
        """Get user by email from PostgreSQL"""
        statement = select(User).where(User.email == email)
        result = await self.session.exec(statement)
        return result.first()

    async def get_by_username(self, username: str) -> User | None:
        """Get user by username from PostgreSQL"""
        statement = select(User).where(User.username == username)
        result = await self.session.exec(statement)
        return result.first()

    async def get_by_id(self, user_id: str) -> User | None:
        """Get user by ID from PostgreSQL"""
        statement = select(User).where(User.id == user_id)
        result = await self.session.exec(statement)
        return result.first()

    async def update(self, user: User) -> User:
        """Update user in PostgreSQL"""
        self.session.add(user)
        await self.session.commit()
        await self.session.refresh(user)
        return user

    async def delete(self, user_id: str) -> bool:
        """Delete user from PostgreSQL"""
        user = await self.get_by_id(user_id)
        if not user:
            return False

        await self.session.delete(user)
        await self.session.commit()
        return True


async def get_user_repository(
    session: AsyncSession = Depends(get_db_session),
) -> UserRepository:
    return UserRepositoryImpl(session)
