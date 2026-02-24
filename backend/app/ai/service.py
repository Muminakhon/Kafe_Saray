import re
from datetime import datetime, timedelta
from typing import Tuple, Optional

from sqlalchemy.ext.asyncio import AsyncSession

from .models import ChatSession, ChatMessage, AiActionLog, ChatSender
from ..dishes.crud import get_dishes
from ..bookings import schemas as booking_schemas


INTENTS = {
    "FAQ_MENU": r"(menu|dishes|food|eat|hungry)",
    "CREATE_BOOKING": r"(book|reservation|table)",
    "CREATE_ORDER": r"(order|buy)",
    "SUPPORT": r"(help|support)",
}


async def detect_intent(message: str) -> str:
    message = message.lower()
    for intent, pattern in INTENTS.items():
        if re.search(pattern, message):
            return intent
    return "SUPPORT"


async def get_or_create_session(
    db: AsyncSession,
    user_id: int,
    session_id: Optional[int] = None
) -> ChatSession:
    if session_id:
        session = await db.get(ChatSession, session_id)
        if session and session.user_id == user_id:
            return session

    session = ChatSession(user_id=user_id)
    db.add(session)
    await db.commit()
    await db.refresh(session)
    return session


async def log_action(db: AsyncSession, session_id: int, action_type: str, details: str = None):
    log = AiActionLog(session_id=session_id, action_type=action_type, details=details)
    db.add(log)
    await db.commit()


async def generate_response(
    db: AsyncSession,
    user_id: int,
    message_text: str,
    session_id: Optional[int] = None
) -> Tuple[str, int]:

    session = await get_or_create_session(db, user_id, session_id)

    user_msg = ChatMessage(session_id=session.id, sender=ChatSender.USER, content=message_text)
    db.add(user_msg)
    await db.commit()

    intent = await detect_intent(message_text)

    response_text = "I'm not sure how to help with that. Try asking for the menu or booking a table."

    if intent == "FAQ_MENU":
        from ..dishes.crud import get_categories, get_dishes
        
        categories = await get_categories(db)
        dishes, _ = await get_dishes(db, limit=100) # Get all available dishes
        
        if not categories:
            response_text = "The menu is currently empty. Please check back later!"
        else:
            cat_list = []
            for cat in categories:
                cat_dishes = [d.name for d in dishes if d.category_id == cat.id]
                if cat_dishes:
                    cat_text = f"**{cat.name}**: {', '.join(cat_dishes)}"
                    cat_list.append(cat_text)
            
            if cat_list:
                response_text = "Here's our full menu:\n\n" + "\n".join(cat_list) + "\n\nAnything looks tasty? I can help you book a table or start an order!"
            else:
                response_text = "We have some dishes available, but they aren't categorized yet. Would you like me to tell you what's popular?"
        
        await log_action(db, session.id, "recommend_menu")

    elif intent == "CREATE_BOOKING":
        response_text = "To book a table, please provide the date and time."

        if "table" in message_text.lower() and "now" in message_text.lower():
            b_data = booking_schemas.BookingCreate(
                table_id=1,
                booking_time=datetime.utcnow() + timedelta(minutes=5),
                guest_count=2,
                duration_minutes=120
            )
            response_text = "I can book Table 1 for you in 5 minutes. Reply 'YES' to confirm."

    elif intent == "SUPPORT":
        response_text = "I am an AI assistant. I can help you browse the menu, book tables, or track orders."

    ai_msg = ChatMessage(session_id=session.id, sender=ChatSender.AI, content=response_text)
    db.add(ai_msg)
    await db.commit()

    return response_text, session.id
