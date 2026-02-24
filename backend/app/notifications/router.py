from typing import Annotated, List
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.database import get_db
from ..auth.dependencies import get_current_active_user
from . import schemas, service

router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.get("/", response_model=List[schemas.NotificationRead])
async def get_notifications(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    return await service.get_my_notifications(db, current_user.id)


@router.post("/{notification_id}/read")
async def mark_read(
    notification_id: int,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    await service.mark_as_read(db, notification_id, current_user.id)
    return {"status": "ok"}


@router.post("/read-all")
async def mark_all_read(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    await service.mark_all_as_read(db, current_user.id)
    return {"status": "ok"}
