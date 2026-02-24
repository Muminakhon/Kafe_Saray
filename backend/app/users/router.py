from typing import Annotated
from fastapi import APIRouter, Depends

from ..users.models import User
from ..users import schemas
from ..auth.dependencies import get_current_active_user

router = APIRouter(prefix="/users", tags=["users"])


@router.get("/me", response_model=schemas.UserRead)
async def read_users_me(current_user: Annotated[User, Depends(get_current_active_user)]):
    return current_user
