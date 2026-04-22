
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def list_categories_readable():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT id, name FROM categories"))
            categories = res.fetchall()
            print("Categories:")
            for cid, name in categories:
                # Encode and decode to handle potential console issues or just use repr
                print(f"ID: {cid}, Name: {name!r}")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(list_categories_readable())
