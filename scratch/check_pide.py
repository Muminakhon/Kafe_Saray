
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def check_pide_dishes():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT name, image_url FROM dishes WHERE image_url ILIKE '%pide%' OR name ILIKE '%пиде%'"))
            dishes = res.fetchall()
            print("Pide dishes:")
            for name, url in dishes:
                print(f"Name: {name}, URL: {url}")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_pide_dishes())
