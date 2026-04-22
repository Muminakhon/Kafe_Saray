from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from fastapi import HTTPException
from ..core.websocket import manager

from .models import Order, OrderItem, OrderStatus
from .schemas import OrderCreate, OrderItemBase
from ..dishes.crud import get_dish
from ..notifications.service import create_notification


async def calculate_total(db: AsyncSession, order: Order):
    total = 0.0
    await db.refresh(order, attribute_names=["items"])

    for item in order.items:
        total += float(item.unit_price) * item.quantity

    order.total_amount = total
    await db.commit()


async def add_order_item(db: AsyncSession, order: Order, item_in: OrderItemBase):
    dish = await get_dish(db, item_in.dish_id)
    if not dish:
        raise HTTPException(404, f"Dish {item_in.dish_id} not found")

    db_item = OrderItem(
        order_id=order.id,
        dish_id=dish.id,
        quantity=item_in.quantity,
        unit_price=dish.price
    )

    db.add(db_item)
    await db.commit()
    await calculate_total(db, order)


async def create_order(db: AsyncSession, order_in: OrderCreate, user_id: int) -> Order:
    # 1. Create order object
    db_order = Order(
        user_id=user_id,
        table_id=order_in.table_id,
        booking_id=order_in.booking_id,
        status=OrderStatus.CREATED,
        total_amount=0.0
    )
    db.add(db_order)
    await db.flush()  # Get ID without committing

    total = 0.0
    # 2. Add items and calculate total locally
    for item_in in order_in.items:
        dish = await get_dish(db, item_in.dish_id)
        if not dish:
            raise HTTPException(404, f"Dish {item_in.dish_id} not found")
        
        db_item = OrderItem(
            order_id=db_order.id,
            dish_id=dish.id,
            quantity=item_in.quantity,
            unit_price=dish.price
        )
        db.add(db_item)
        total += float(dish.price) * item_in.quantity

    # 3. Update final total and commit everything
    db_order.total_amount = total
    await db.commit()
    
    # 4. Refresh with items AND their dishes for the response schema
    result = await db.execute(
        select(Order)
        .options(selectinload(Order.items).selectinload(OrderItem.dish))
        .where(Order.id == db_order.id)
    )
    db_order = result.scalar_one()
    
    # Notify admins
    await manager.broadcast({
        "type": "NEW_ORDER",
        "order": {
            "id": db_order.id,
            "total_amount": float(db_order.total_amount),
            "status": db_order.status.value
        }
    }, "admin")

    return db_order


async def update_order_status(db: AsyncSession, order_id: int, new_status: OrderStatus):
    order = await db.get(Order, order_id)
    if not order:
        raise HTTPException(404, "Order not found")

    old_status = order.status
    order.status = new_status
    await db.commit()

    if new_status == OrderStatus.READY and old_status != OrderStatus.READY:
        await create_notification(db, order.user_id, f"Order #{order.id} is READY!")
    elif new_status == OrderStatus.CANCELLED:
        await create_notification(db, order.user_id, f"Order #{order.id} was CANCELLED.")

    await db.refresh(order, attribute_names=["items"])
    return order


async def get_user_orders(db: AsyncSession, user_id: int):
    result = await db.execute(
        select(Order)
        .options(selectinload(Order.items).selectinload(OrderItem.dish))
        .where(Order.user_id == user_id)
        .order_by(Order.created_at.desc())
    )
    return result.scalars().all()


async def get_all_orders(db: AsyncSession):
    result = await db.execute(
        select(Order)
        .options(selectinload(Order.items).selectinload(OrderItem.dish))
        .order_by(Order.created_at.desc())
    )
    return result.scalars().all()
