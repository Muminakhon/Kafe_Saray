
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text
import collections

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def find_duplicates():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT id, name FROM categories"))
            categories = res.fetchall()
            
            names = collections.defaultdict(list)
            for cid, name in categories:
                clean_name = name.strip()
                names[clean_name].append((cid, name))
            
            print("Duplicates found:")
            for clean_name, instances in names.items():
                if len(instances) > 1:
                    print(f"Name: '{clean_name}'")
                    for cid, raw_name in instances:
                        print(f"  ID: {cid}, Raw: '{raw_name}'")
            
            # Find which one has dishes
            for clean_name, instances in names.items():
                if len(instances) > 1:
                    for cid, _ in instances:
                        dish_res = await conn.execute(text("SELECT count(*) FROM dishes WHERE category_id = :cid"), {"cid": cid})
                        count = dish_res.scalar()
                        print(f"Category ID {cid} ('{clean_name}') has {count} dishes.")

    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(find_duplicates())
