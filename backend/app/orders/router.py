from typing import Annotated, List
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.database import get_db
from ..auth.dependencies import get_current_active_user, get_current_admin_user
from . import schemas, service, models

router = APIRouter(prefix="/orders", tags=["orders"])


@router.post("/", response_model=schemas.OrderRead)
async def create_order(
    order: schemas.OrderCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    return await service.create_order(db, order, current_user.id)


@router.get("/my", response_model=List[schemas.OrderRead])
async def get_my_orders(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    return await service.get_user_orders(db, current_user.id)


@router.get("/all", response_model=List[schemas.OrderRead])
async def get_all_orders(
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await service.get_all_orders(db)


@router.get("/admin/all", response_model=List[schemas.OrderRead])
async def get_all_orders_admin_alias(
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await service.get_all_orders(db)


@router.put("/{order_id}/status", response_model=schemas.OrderRead)
@router.patch("/{order_id}/status", response_model=schemas.OrderRead)
async def update_status(
    order_id: int,
    payload: schemas.OrderStatusUpdate,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await service.update_order_status(db, order_id, payload.status)
