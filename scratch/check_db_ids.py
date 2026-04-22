import asyncio
from app.core.database import AsyncSessionLocal
from sqlalchemy import select
from app.dishes.models import Dish

async def check_dishes():
    async with AsyncSessionLocal() as session:
        result = await session.execute(select(Dish.id, Dish.name))
        dishes = result.all()
        for d in dishes:
            print(f"ID: {d[0]}, Name: {d[1]}")

if __name__ == "__main__":
    asyncio.run(check_dishes())
