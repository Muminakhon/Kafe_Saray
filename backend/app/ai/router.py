from datetime import datetime, timedelta

from fastapi import APIRouter, Depends
from openai import AsyncOpenAI
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from ..auth.dependencies import get_current_active_user, get_current_admin_user
from ..bookings.models import Booking
from ..core.config import settings
from ..core.database import get_db
from ..dishes.crud import get_categories, get_dishes
from ..tables.crud import get_tables
from ..users.models import User
from . import schemas
from .models import AiActionLog, ChatMessage, ChatSender, ChatSession

router = APIRouter(prefix="/ai", tags=["AI"])

client = AsyncOpenAI(
    api_key=settings.GROQ_API_KEY,
    base_url="https://api.groq.com/openai/v1",
)


class ChatRequest(BaseModel):
    message: str


@router.post("/chat")
async def chat_ai(
    data: ChatRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    try:
        categories = await get_categories(db)
        dishes, _ = await get_dishes(db, limit=100)
        tables = await get_tables(db)

        bookings_stmt = (
            select(Booking)
            .options(selectinload(Booking.table))
            .order_by(Booking.booking_time.desc())
        )
        all_bookings = (await db.execute(bookings_stmt)).scalars().all()

        menu_parts = []
        for cat in categories:
            cat_dishes = [f"{d.name} ({d.price} Сомони)" for d in dishes if d.category_id == cat.id]
            if cat_dishes:
                menu_parts.append(f"{cat.name}: {', '.join(cat_dishes)}")
        full_menu = "\n".join(menu_parts) if menu_parts else "Меню пока пусто."

        table_info = [f"#{t.number} ({t.type}, {t.capacity} мест)" for t in tables]

        now = datetime.utcnow()
        recent_bookings = []
        for booking in all_bookings:
            booking_time = booking.booking_time.replace(tzinfo=None) if booking.booking_time.tzinfo else booking.booking_time
            if booking_time > now - timedelta(hours=5) and booking.status in ["CONFIRMED", "PENDING"]:
                table_num = booking.table.number if booking.table else "?"
                recent_bookings.append(f"Стол {table_num}: {booking_time.strftime('%H:%M')} ({booking.duration_minutes} мин)")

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
        response = await client.chat.completions.create(
            model="llama-3.3-70b-versatile",
            messages=[{"role": "user", "content": prompt}],
        )

        reply_text = response.choices[0].message.content or ""

        session_stmt = select(ChatSession).where(
            ChatSession.user_id == current_user.id,
            ChatSession.created_at >= datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0),
        )
        res = await db.execute(session_stmt)
        chat_session = res.scalars().first()

        if not chat_session:
            chat_session = ChatSession(user_id=current_user.id)
            db.add(chat_session)
            await db.flush()

        user_msg = ChatMessage(
            session_id=chat_session.id,
            sender=ChatSender.USER,
            content=data.message,
        )
        ai_msg = ChatMessage(
            session_id=chat_session.id,
            sender=ChatSender.AI,
            content=reply_text,
        )
        db.add_all([user_msg, ai_msg])
        await db.commit()

        return {"reply": reply_text}
    except Exception as e:
        print(f"AI ERROR: {str(e)}")
        return {"reply": f"Извините, произошла ошибка: {str(e)}"}


@router.get("/logs", response_model=list[schemas.AiLogRead])
async def get_ai_logs(
    db: AsyncSession = Depends(get_db),
    admin: User = Depends(get_current_admin_user),
):
    stmt = (
        select(AiActionLog)
        .options(selectinload(AiActionLog.session))
        .order_by(AiActionLog.created_at.desc())
        .limit(200)
    )
    result = await db.execute(stmt)
    logs = result.scalars().all()

    return [
        schemas.AiLogRead(
            id=log.id,
            action=log.action_type,
            details=log.details,
            timestamp=log.created_at,
            user_id=log.session.user_id if log.session else None,
        )
        for log in logs
    ]
