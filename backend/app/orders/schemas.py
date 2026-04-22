from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime
from .models import OrderStatus


class OrderItemBase(BaseModel):
    dish_id: int
    quantity: int


class OrderItemRead(OrderItemBase):
    id: int
    unit_price: float
    dish_name: Optional[str] = None

    class Config:
        from_attributes = True


class OrderCreate(BaseModel):
    table_id: Optional[int] = None
    booking_id: Optional[int] = None
    items: List[OrderItemBase] = []


class OrderRead(BaseModel):
    id: int
    user_id: int
    total_amount: float
    status: OrderStatus
    created_at: datetime
    items: List[OrderItemRead]

    class Config:
        from_attributes = True


class OrderStatusUpdate(BaseModel):
    status: OrderStatus
