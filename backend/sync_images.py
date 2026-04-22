
import os
import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text
import sys

# Настройки
DATABASE_URL = "postgresql+asyncpg://postgres:123456@localhost:5432/kafe"
# Путь к папе с изображениями относительно корня проекта
IMAGE_DIR = r"C:\Users\user\Desktop\KAFE\frontend\public\menu"

async def sync_menu_images():
    # 1. Сбор всех существующих файлов
    existing_files = set()
    print(f"Checking images in: {IMAGE_DIR}")
    for root, dirs, files in os.walk(IMAGE_DIR):
        for file in files:
            # Получаем относительный путь от 'public'
            # Пример: C:\...\public\menu\Breakfast\1.png -> /menu/Breakfast/1.png
            abs_path = os.path.join(root, file)
            rel_path = os.path.relpath(abs_path, os.path.join(IMAGE_DIR, ".."))
            formatted = "/" + rel_path.replace("\\", "/")
            existing_files.add(formatted.lower()) # Регистронезависимо

    print(f"Found {len(existing_files)} valid image files in local folders.")

    engine = create_async_engine(DATABASE_URL)
    try:
        async with engine.begin() as conn:
            # 2. Получаем все блюда
            res = await conn.execute(text("SELECT id, name, image_url, is_available FROM dishes"))
            dishes = res.fetchall()
            
            to_hide = []
            to_show = []
            
            for did, name, url, is_available in dishes:
                if not url:
                    if is_available:
                        to_hide.append(did)
                    continue
                
                url_lower = url.lower().strip()
                if url_lower in existing_files:
                    if not is_available:
                        to_show.append(did)
                else:
                    if is_available:
                        to_hide.append(did)
            
            # 3. Обновляем базу
            if to_hide:
                print(f"Hiding {len(to_hide)} dishes with missing images...")
                await conn.execute(text("UPDATE dishes SET is_available = false WHERE id = ANY(:ids)"), {"ids": to_hide})
            
            if to_show:
                print(f"Enabling {len(to_show)} dishes with newly found images...")
                await conn.execute(text("UPDATE dishes SET is_available = true WHERE id = ANY(:ids)"), {"ids": to_show})
            
            print("Sync complete.")
            print(f"Results: {len(to_hide)} hidden, {len(to_show)} activated.")

    except Exception as e:
        print(f"Error during sync: {e}")
    finally:
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(sync_menu_images())
