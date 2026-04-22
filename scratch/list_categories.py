
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def list_categories():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT id, name FROM categories ORDER BY name"))
            categories = res.fetchall()
            print("Categories in DB:")
            for cid, name in categories:
                print(f"ID: {cid}, Name: '{name}'")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(list_categories())
