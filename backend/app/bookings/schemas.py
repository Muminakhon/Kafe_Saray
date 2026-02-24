from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from .models import BookingStatus


class BookingBase(BaseModel):
    table_id: int
    booking_time: datetime
    guest_count: int
    duration_minutes: int = 120
    notes: Optional[str] = None


class BookingCreate(BookingBase):
    pass


class BookingRead(BookingBase):
    id: int
    user_id: int
    status: BookingStatus
    created_at: datetime

    class Config:
        from_attributes = True
