
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text
import collections

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"

async def cleanup_categories_advanced():
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.begin() as conn:
            res = await conn.execute(text("SELECT id, name FROM categories"))
            categories = res.fetchall()
            
            # Grouping by normalized name
            def normalize(name):
                n = name.lower()
                n = n.replace("блюда", "")
                n = n.replace("меню", "")
                return n.strip()

            groups = collections.defaultdict(list)
            for cid, name in categories:
                groups[normalize(name)].append((cid, name))
            
            for clean_name, instances in groups.items():
                if len(instances) > 1:
                    print(f"Duplicates for '{clean_name}': {[r[1] for r in instances]}")
                    counts = []
                    for cid, name in instances:
                        dish_count = (await conn.execute(text("SELECT count(*) FROM dishes WHERE category_id = :cid"), {"cid": cid})).scalar()
                        counts.append((dish_count, cid, name))
                    
                    counts.sort(key=lambda x: (-x[0], x[1]))
                    master_count, master_id, master_name = counts[0]
                    slaves = counts[1:]
                    
                    for s_count, s_id, s_name in slaves:
                        print(f"  Merging ID {s_id} ('{s_name}') into ID {master_id} ('{master_name}')")
                        await conn.execute(text("UPDATE dishes SET category_id = :master_id WHERE category_id = :slave_id"), 
                                         {"master_id": master_id, "slave_id": s_id})
                        await conn.execute(text("DELETE FROM categories WHERE id = :slave_id"), {"slave_id": s_id})
            
            print("Cleanup complete.")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(cleanup_categories_advanced())
