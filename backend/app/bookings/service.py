from datetime import timedelta, datetime
from typing import List
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from fastapi import HTTPException

from .models import Booking, BookingStatus
from .schemas import BookingCreate


async def check_availability(
    db: AsyncSession,
    table_id: int,
    start_time: datetime,
    duration_minutes: int
) -> bool:
    end_time = start_time + timedelta(minutes=duration_minutes)

    stmt = select(Booking).where(
        Booking.table_id == table_id,
        Booking.status.in_([BookingStatus.PENDING, BookingStatus.CONFIRMED]),
        Booking.booking_time < end_time
    )

    bookings = (await db.execute(stmt)).scalars().all()

    for b in bookings:
        b_end = b.booking_time + timedelta(minutes=b.duration_minutes)
        if start_time < b_end and end_time > b.booking_time:
            return False

    return True


async def create_booking(db: AsyncSession, booking_in: BookingCreate, user_id: int) -> Booking:
    is_free = await check_availability(
        db, booking_in.table_id, booking_in.booking_time, booking_in.duration_minutes
    )
    if not is_free:
        raise HTTPException(status_code=409, detail="Table is already booked for this time")

    db_obj = Booking(**booking_in.model_dump(), user_id=user_id, status=BookingStatus.PENDING)
    db.add(db_obj)
    await db.commit()
    await db.refresh(db_obj)
    return db_obj


async def get_user_bookings(db: AsyncSession, user_id: int) -> List[Booking]:
    result = await db.execute(
        select(Booking).where(Booking.user_id == user_id).order_by(Booking.booking_time.desc())
    )
    return result.scalars().all()


async def get_all_bookings(db: AsyncSession) -> List[Booking]:
    result = await db.execute(select(Booking).order_by(Booking.booking_time.desc()))
    return result.scalars().all()
