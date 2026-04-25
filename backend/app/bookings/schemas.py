from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
from .models import BookingStatus


class BookingBase(BaseModel):
    table_id: int
    booking_time: datetime
    guest_count: int = Field(..., ge=1)
    duration_minutes: int = Field(default=120, gt=0)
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
