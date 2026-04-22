
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def check_hot_dishes():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            c4 = (await conn.execute(text("SELECT count(*) FROM dishes WHERE category_id = 4"))).scalar()
            c30 = (await conn.execute(text("SELECT count(*) FROM dishes WHERE category_id = 30"))).scalar()
            print(f"ID 4 (Горячие блюда): {c4} dishes")
            print(f"ID 30 (Горячие): {c30} dishes")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_hot_dishes())
