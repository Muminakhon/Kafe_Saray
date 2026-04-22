import json
import asyncio
import logging
from typing import Dict, Any
from datetime import datetime, timedelta

from fastapi import APIRouter, WebSocket, WebSocketDisconnect, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from openai import AsyncOpenAI

from ..core.config import settings
from ..core.database import get_db, AsyncSessionLocal
from ..core.websocket import manager
from ..dishes.crud import get_categories, get_dishes
from ..tables.crud import get_tables
from ..auth.dependencies import get_current_user
from ..users.models import User
from .models import ChatSession, ChatMessage, ChatSender
from .tools import check_table_availability, get_current_menu

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("ai_ws")
client = AsyncOpenAI(
    api_key=settings.GROQ_API_KEY,
    base_url="https://api.groq.com/openai/v1"
)

router = APIRouter(prefix="/ws/ai", tags=["AI WS"])

# Manual cache for AI context to reduce DB hits
_ai_context_cache: Dict[str, Any] = {
    "data": None,
    "expiry": None
}

async def get_ai_context(db: AsyncSession):
    global _ai_context_cache
    now = datetime.utcnow()
    
    # Check manual cache first (valid for 5 minutes)
    if _ai_context_cache["data"] and _ai_context_cache["expiry"] and _ai_context_cache["expiry"] > now:
        logger.info("Using cached AI context")
        return _ai_context_cache["data"]

    logger.info("Fetching fresh AI context from database...")
    from ..bookings.models import Booking
    from sqlalchemy.orm import selectinload
    from sqlalchemy import select
    
    # Sequential execution to avoid AsyncSession concurrency issues
    try:
        categories = await get_categories(db)
        dishes_result = await get_dishes(db, limit=100)
        dishes = dishes_result[0]
        tables = await get_tables(db)
        
        stmt = select(Booking).options(selectinload(Booking.table)).order_by(Booking.booking_time.desc())
        all_bookings = (await db.execute(stmt)).scalars().all()
        logger.info(f"Context fetched: {len(categories)} cats, {len(dishes)} dishes, {len(tables)} tables")
    except Exception as e:
        logger.error(f"Error fetching AI context: {e}")
        return _ai_context_cache["data"] or {
            "full_menu": "Ошибка загрузки меню",
            "table_info": "",
            "bookings_str": "",
            "now_str": now.strftime('%H:%M')
        }
    
    menu_parts = []
    for cat in categories:
        cat_dishes = [f"{d.name} ({d.price} сомони)" for d in dishes if d.category_id == cat.id]
        if cat_dishes:
            menu_parts.append(f"{cat.name}: {', '.join(cat_dishes)}")
    full_menu = "\n".join(menu_parts) if menu_parts else "Меню пока пусто."

    table_info = [f"#{t.number} ({t.type}, {t.capacity} мест)" for t in tables]
    
    now = datetime.utcnow()
    recent_bookings = []
    for b in all_bookings:
        b_time = b.booking_time.replace(tzinfo=None) if b.booking_time.tzinfo else b.booking_time
        if b_time > now - timedelta(hours=5) and b.status in ["CONFIRMED", "PENDING"]:
            table_num = b.table.number if b.table else "?"
            recent_bookings.append(f"Стол {table_num}: {b_time.strftime('%H:%M')} ({b.duration_minutes} мин)")
    
    bookings_str = "\n".join(recent_bookings) if recent_bookings else "Бронирований на ближайшее время нет."
    
    ctx = {
        "full_menu": full_menu,
        "table_info": ", ".join(table_info),
        "bookings_str": bookings_str,
        "now_str": now.strftime('%H:%M, %d %B')
    }
    
    # Update cache
    _ai_context_cache["data"] = ctx
    _ai_context_cache["expiry"] = now + timedelta(minutes=5)
    
    return ctx

# router and tools definition ...
router = APIRouter(prefix="/ws/ai", tags=["AI WS"])

groq_tools = [
    {
        "type": "function",
        "function": {
            "name": "check_table_availability",
            "description": "Проверяет наличие свободного стола.",
            "parameters": {
                "type": "object",
                "properties": {
                    "date_str": {"type": "string"},
                    "time_str": {"type": "string"},
                    "guest_count": {"type": "integer"}
                },
                "required": ["date_str", "time_str", "guest_count"]
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "get_current_menu",
            "description": "Возвращает актуальное меню.",
            "parameters": {"type": "object", "properties": {}}
        }
    }
]

@router.websocket("/chat")
async def websocket_ai_chat(
    websocket: WebSocket, 
    token: str = Query(None)
):
    if not token:
        await websocket.accept()
        await websocket.send_json({"type": "error", "message": "No token"})
        await websocket.close()
        return

    try:
        async with AsyncSessionLocal() as db:
            current_user = await get_current_user(token, db)
            print(f"AI WS: User {current_user.email} connected")
    except Exception as e:
        print(f"AI WS Auth Error: {e}")
        await websocket.accept()
        await websocket.send_json({"type": "error", "message": f"Auth error"})
        await websocket.close()
        return

    await manager.connect(websocket, "ai")
    
    # Импортируем реальные асинхронные функции внутри обработчика
    from .tools import check_table_availability as real_check_availability
    from .tools import get_current_menu as real_get_menu
    
    try:
        while True:
            data = await websocket.receive_text()
            message_data = json.loads(data)
            user_message = message_data.get("message", "")
            if not user_message: continue
            
            print(f"AI WS: Received message: {user_message[:30]}...")
            await websocket.send_json({"type": "processing"})
            
            async with AsyncSessionLocal() as db:
                context = await get_ai_context(db)
                system_instruction = f"Ты — ИИ-помощник кафе Saray. Наш адрес: 20-й микрорайон, 78, Худжанд. Время: {context['now_str']}. Используй инструменты для меню и столов (возвращай красивые ответы)."
                
                messages = [
                    {"role": "system", "content": system_instruction},
                    {"role": "user", "content": user_message}
                ]
                
                full_response = ""
                try:
                    # Step 1: Detect if tool call is needed
                    response = await client.chat.completions.create(
                        model="llama-3.3-70b-versatile",
                        messages=messages,
                        tools=groq_tools,
                        tool_choice="auto"
                    )
                    
                    message = response.choices[0].message
                    if message.tool_calls:
                        messages.append(message)
                        for tool_call in message.tool_calls:
                            print(f"AI WS: Handling tool call -> {tool_call.function.name}")
                            await websocket.send_json({"type": "content", "delta": f"*(Проверяю данные...)*\n"})
                            
                            args = json.loads(tool_call.function.arguments)
                            if tool_call.function.name == "check_table_availability":
                                result = await real_check_availability(db, **args)
                            elif tool_call.function.name == "get_current_menu":
                                result = await real_get_menu(db)
                            else:
                                result = "Инструмент не найден."
                                
                            messages.append({
                                "role": "tool",
                                "tool_call_id": tool_call.id,
                                "name": tool_call.function.name,
                                "content": str(result)
                            })
                            
                        # Step 2: Stream final answer with tool result
                        stream = await client.chat.completions.create(
                            model="llama-3.3-70b-versatile",
                            messages=messages,
                            stream=True
                        )
                        async for chunk in stream:
                            if chunk.choices and chunk.choices[0].delta.content:
                                text = chunk.choices[0].delta.content
                                full_response += text
                                await websocket.send_json({"type": "content", "delta": text, "full_text": full_response})
                    else:
                        # Direct response no tools
                        if message.content:
                            full_response = message.content
                            await websocket.send_json({"type": "content", "delta": full_response, "full_text": full_response})
                            
                    await websocket.send_json({"type": "done", "full_text": full_response})
                    print("AI WS: Response finished")
                except Exception as stream_err:
                    print(f"AI WS Stream Error: {stream_err}")
                    await websocket.send_json({"type": "error", "message": f"Ошибка AI: {str(stream_err)}"})

                # Логирование в БД
                try:
                    chat_session = (await db.execute(
                        select(ChatSession)
                        .where(ChatSession.user_id == current_user.id)
                        .order_by(ChatSession.created_at.desc())
                        .limit(1)
                    )).scalars().first()
                    
                    if not chat_session:
                        chat_session = ChatSession(user_id=current_user.id)
                        db.add(chat_session); await db.flush()
                        
                    db.add(ChatMessage(session_id=chat_session.id, sender=ChatSender.USER, content=user_message))
                    db.add(ChatMessage(session_id=chat_session.id, sender=ChatSender.AI, content=full_response))
                    await db.commit()
                except Exception as log_err:
                    print(f"AI WS Log Error: {log_err}")
            
    except WebSocketDisconnect:
        print("AI WS: Disconnected")
        manager.disconnect(websocket, "ai")
    except Exception as e:
        print(f"AI WS CRITICAL ERROR: {e}")
        try:
            await websocket.send_json({"type": "error", "message": f"Ошибка сервера: {str(e)}"})
        except: pass
        manager.disconnect(websocket, "ai")
