
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def list_categories_to_file():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT id, name FROM categories"))
            categories = res.fetchall()
            with open("categories_list.txt", "w", encoding="utf-8") as f:
                for cid, name in categories:
                    f.write(f"ID: {cid}, Name: {name}\n")
            print("Wrote categories to categories_list.txt")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(list_categories_to_file())
