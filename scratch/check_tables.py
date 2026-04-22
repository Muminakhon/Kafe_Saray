
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def check():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            print("--- TABLES ---")
            res = await conn.execute(text("SELECT id, number FROM tables ORDER BY id"))
            for row in res:
                print(f"ID: {row[0]}, Number: {row[1]}")
            
            print("\n--- BOOKINGS (last 5) ---")
            res = await conn.execute(text("SELECT id, table_id, user_id FROM bookings ORDER BY id DESC LIMIT 5"))
            for row in res:
                print(f"Booking ID: {row[0]}, Table ID: {row[1]}, User ID: {row[2]}")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check())
