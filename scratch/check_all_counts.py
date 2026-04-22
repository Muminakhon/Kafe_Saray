
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def check_all_counts():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT id, name FROM categories"))
            cats = res.fetchall()
            print("Categories and Dish Counts:")
            for cid, name in cats:
                count = (await conn.execute(text("SELECT count(*) FROM dishes WHERE category_id = :cid"), {"cid": cid})).scalar()
                print(f"ID {cid} ({name}): {count} dishes")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_all_counts())
