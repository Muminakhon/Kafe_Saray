
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def check_db():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            # Check if users table exists
            res = await conn.execute(text("SELECT tablename FROM pg_catalog.pg_tables WHERE schemaname = 'public'"))
            tables = [row[0] for row in res]
            print(f"Tables: {tables}")
            
            if 'roles' in tables:
                res = await conn.execute(text("SELECT name FROM roles"))
                roles = [row[0] for row in res]
                print(f"Roles: {roles}")
            else:
                print("Table 'roles' not found")
                
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_db())
