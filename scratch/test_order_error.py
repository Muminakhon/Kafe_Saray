import asyncio
from app.core.database import AsyncSessionLocal
from app.orders.service import create_order
from app.orders.schemas import OrderCreate, OrderItemBase

async def test_order():
    async with AsyncSessionLocal() as session:
        try:
            order_in = OrderCreate(
                items=[OrderItemBase(dish_id=602, quantity=1)]
            )
            # Use user_id=1 (Admin)
            order = await create_order(session, order_in, user_id=1)
            print(f"Order created: {order.id}")
            for item in order.items:
                print(f"Item: {item.dish_name}")
        except Exception as e:
            print(f"ERROR: {str(e)}")
            import traceback
            traceback.print_exc()

if __name__ == "__main__":
    asyncio.run(test_order())
