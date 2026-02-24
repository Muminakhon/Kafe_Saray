from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel
from datetime import datetime, timedelta
from google import genai
import os

from ..core.database import get_db
from ..dishes.crud import get_categories, get_dishes

router = APIRouter(prefix="/ai", tags=["AI"])

client = genai.Client(api_key="AIzaSyDmM_lXMVVDygvKe5lFdHcASrVX0KMBgmE")


class ChatRequest(BaseModel):
    message: str


@router.post("/chat")
async def chat_ai(data: ChatRequest, db: AsyncSession = Depends(get_db)):
    from ..bookings.service import get_all_bookings
    from ..tables.crud import get_tables
    
    try:
        # 1. Fetch live data
        categories = await get_categories(db)
        dishes, _ = await get_dishes(db, limit=100)
        tables = await get_tables(db)
        
        # Get bookings with table relationship
        from sqlalchemy.orm import selectinload
        from sqlalchemy import select
        from ..bookings.models import Booking
        stmt = select(Booking).options(selectinload(Booking.table)).order_by(Booking.booking_time.desc())
        all_bookings = (await db.execute(stmt)).scalars().all()
        
        # 2. Format menu
        menu_parts = []
        for cat in categories:
            cat_dishes = [f"{d.name} ({d.price} сомони)" for d in dishes if d.category_id == cat.id]
            if cat_dishes:
                menu_parts.append(f"{cat.name}: {', '.join(cat_dishes)}")
        full_menu = "\n".join(menu_parts) if menu_parts else "Меню пока пусто."

        # 3. Format Tables & Bookings for AI
        table_info = [f"#{t.number} ({t.type}, {t.capacity} мест)" for t in tables]
        
        # Only active/upcoming bookings for context
        now = datetime.utcnow()
        recent_bookings = []
        for b in all_bookings:
            # Handle timezone comparison
            b_time = b.booking_time.replace(tzinfo=None) if b.booking_time.tzinfo else b.booking_time
            if b_time > now - timedelta(hours=5) and b.status in ["CONFIRMED", "PENDING"]:
                table_num = b.table.number if b.table else "?"
                recent_bookings.append(f"Стол {table_num}: {b_time.strftime('%H:%M')} ({b.duration_minutes} мин)")
        
        bookings_str = "\n".join(recent_bookings) if recent_bookings else "Бронирований на ближайшее время нет."

        prompt = f"""
Ты помощник кафе Saray. 
Отвечай красиво, кратко и дружелюбно.

Текущее время сервера: {now.strftime('%H:%M, %d %B')}

Актуальное меню кафе:
{full_menu}

Список столиков:
{', '.join(table_info)}

Текущие бронирования (для проверки занятости):
{bookings_str}

ИНСТРУКЦИЯ ПО БРОНИРОВАНИЮ:
- Если клиент спрашивает, свободен ли стол, проверь список бронирований выше.
- Если брони нет в списке на это время (+/- 2 часа), считай стол свободным.
- Приглашай клиентов бронировать столы на странице бронирования, где есть интерактивная карта.

Сообщение клиента: {data.message}
"""
        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents=prompt
        )

        return {"reply": response.text}
    except Exception as e:
        # Log error and return fallback
        print(f"AI ERROR: {str(e)}")
        return {"reply": f"Извините, произошла ошибка: {str(e)}"}
