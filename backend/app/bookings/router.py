from typing import Annotated, List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.database import get_db
from ..auth.dependencies import get_current_active_user, get_current_admin_user
from . import schemas, service, models
from ..notifications.service import create_notification
from ..core.websocket import manager

router = APIRouter(prefix="/bookings", tags=["bookings"])


@router.post("/", response_model=schemas.BookingRead)
async def create_booking(
    booking: schemas.BookingCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    return await service.create_booking(db, booking, current_user.id)


@router.get("/my", response_model=List[schemas.BookingRead])
async def read_my_bookings(
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    return await service.get_user_bookings(db, current_user.id)


@router.get("/all", response_model=List[schemas.BookingRead])
async def read_all_bookings(
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await service.get_all_bookings(db)


@router.post("/{booking_id}/confirm")
async def confirm_booking(
    booking_id: int,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    booking = await db.get(models.Booking, booking_id)
    if not booking:
        raise HTTPException(404, "Booking not found")

    booking.status = models.BookingStatus.CONFIRMED
    await db.commit()

    await create_notification(db, booking.user_id, f"Your booking for Table {booking.table_id} is CONFIRMED!")
    return {"status": "confirmed"}


@router.post("/{booking_id}/cancel")
async def cancel_booking(
    booking_id: int,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_user=Depends(get_current_active_user)
):
    booking = await db.get(models.Booking, booking_id)
    if not booking:
        raise HTTPException(404, "Booking not found")

    if booking.user_id != current_user.id:
        raise HTTPException(403, "Not allowed")

    booking.status = models.BookingStatus.CANCELLED
    await db.commit()

    await manager.broadcast({
        "type": "TABLE_STATUS_CHANGED",
        "table_id": booking.table_id,
        "status": "FREE",
        "booking_time": str(booking.booking_time),
        "duration_minutes": booking.duration_minutes
    }, "tables")

    return {"status": "cancelled"}
