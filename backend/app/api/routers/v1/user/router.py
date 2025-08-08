from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException

from app.repository.user import UserRepository, get_user_repository

from .models import UserCreate, UserResponse, UserUpdate

router = APIRouter(prefix="/users", tags=["users"])


@router.post("/", response_model=UserResponse, status_code=201)
async def create_user(
    user_data: UserCreate,
    user_repo: UserRepository = Depends(get_user_repository),
) -> UserResponse:
    """Create a new user."""
    try:
        user = await user_repo.create(
            email=user_data.email,
            username=user_data.username,
            full_name=user_data.full_name,
        )
        return UserResponse(
            id=user.id,
            email=user.email,
            username=user.username,
            full_name=user.full_name,
            is_active=user.is_active,
            is_superuser=user.is_superuser,
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: UUID,
    user_repo: UserRepository = Depends(get_user_repository),
) -> UserResponse:
    """Get user by ID."""
    user = await user_repo.get_by_id(str(user_id))
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    return UserResponse(
        id=user.id,
        email=user.email,
        username=user.username,
        full_name=user.full_name,
        is_active=user.is_active,
        is_superuser=user.is_superuser,
    )


@router.get("/by-email/{email}", response_model=UserResponse)
async def get_user_by_email(
    email: str,
    user_repo: UserRepository = Depends(get_user_repository),
) -> UserResponse:
    """Get user by email."""
    user = await user_repo.get_by_email(email)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    return UserResponse(
        id=user.id,
        email=user.email,
        username=user.username,
        full_name=user.full_name,
        is_active=user.is_active,
        is_superuser=user.is_superuser,
    )


@router.get("/by-username/{username}", response_model=UserResponse)
async def get_user_by_username(
    username: str,
    user_repo: UserRepository = Depends(get_user_repository),
) -> UserResponse:
    """Get user by username."""
    user = await user_repo.get_by_username(username)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    return UserResponse(
        id=user.id,
        email=user.email,
        username=user.username,
        full_name=user.full_name,
        is_active=user.is_active,
        is_superuser=user.is_superuser,
    )


@router.patch("/{user_id}", response_model=UserResponse)
async def update_user(
    user_id: UUID,
    user_data: UserUpdate,
    user_repo: UserRepository = Depends(get_user_repository),
) -> UserResponse:
    """Update user."""
    user = await user_repo.get_by_id(str(user_id))
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    # Update fields if provided
    if user_data.email is not None:
        user.email = user_data.email
    if user_data.username is not None:
        user.username = user_data.username
    if user_data.full_name is not None:
        user.full_name = user_data.full_name
    if user_data.is_active is not None:
        user.is_active = user_data.is_active

    user = await user_repo.update(user)

    return UserResponse(
        id=user.id,
        email=user.email,
        username=user.username,
        full_name=user.full_name,
        is_active=user.is_active,
        is_superuser=user.is_superuser,
    )


@router.delete("/{user_id}", status_code=204)
async def delete_user(
    user_id: UUID,
    user_repo: UserRepository = Depends(get_user_repository),
) -> None:
    """Delete user."""
    deleted = await user_repo.delete(str(user_id))
    if not deleted:
        raise HTTPException(status_code=404, detail="User not found")
