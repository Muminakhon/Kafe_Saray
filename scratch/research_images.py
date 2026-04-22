
import os
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"
IMAGE_DIR = r"C:\Users\user\Desktop\KAFE\frontend\public\menu"

def get_existing_images():
    existing = set()
    for root, dirs, files in os.walk(IMAGE_DIR):
        for file in files:
            rel_path = os.path.relpath(os.path.join(root, file), os.path.dirname(IMAGE_DIR))
            # Format to /menu/...
            formatted = "/" + rel_path.replace("\\", "/")
            existing.add(formatted)
    return existing

async def check_dishes():
    existing_images = get_existing_images()
    # print(f"Sample existing: {list(existing_images)[:5]}")
    
    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.connect() as conn:
            res = await conn.execute(text("SELECT id, name, image_url, is_available FROM dishes"))
            dishes = res.fetchall()
            
            missing_images = []
            for did, name, url, is_available in dishes:
                if not url:
                    missing_images.append((did, name, "None"))
                elif url not in existing_images:
                    # Try case-insensitive or slight variations if needed
                    # but usually they should match
                    missing_images.append((did, name, url))
            
            print(f"Total dishes: {len(dishes)}")
            print(f"Dishes with missing/invalid images: {len(missing_images)}")
            if missing_images:
                print("Samples of missing images:")
                for did, name, url in missing_images[:10]:
                    print(f"ID {did}: {name} -> {url}")
                    
    except Exception as e:
        print(f"Error: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(check_dishes())
