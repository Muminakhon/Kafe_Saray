from datetime import datetime, timedelta
from typing import List, Optional
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from ..bookings.models import Booking, BookingStatus
from ..bookings.service import check_availability
from ..tables.crud import get_tables
from ..dishes.crud import get_categories, get_dishes

async def check_table_availability(
    db: AsyncSession, 
    date_str: str, 
    time_str: str, 
    guest_count: int
) -> str:
    """
    Проверяет наличие свободных столов на указанную дату и время.
    date_str: Дата в формате 'YYYY-MM-DD'
    time_str: Время в формате 'HH:MM'
    guest_count: Количество гостей
    """
    try:
        booking_time = datetime.strptime(f"{date_str} {time_str}", "%Y-%m-%d %H:%M")
    except ValueError:
        return "Неверный формат даты или времени. Используйте YYYY-MM-DD и HH:MM."

    tables = await get_tables(db)
    available_tables = []

    for table in tables:
        if table.capacity >= guest_count:
            is_free = await check_availability(db, table.id, booking_time, 120) # По умолчанию 2 часа
            if is_free:
                available_tables.append(f"Стол №{table.number} ({table.type}, до {table.capacity} чел.)")

    if not available_tables:
        return f"К сожалению, на {date_str} в {time_str} нет свободных столов на {guest_count} чел."
    
    return f"На {date_str} в {time_str} свободны следующие столы:\n" + "\n".join(available_tables)

async def get_current_menu(db: AsyncSession) -> str:
    """
    Возвращает актуальное меню кафе со всеми категориями и блюдами.
    """
    categories = await get_categories(db)
    dishes_result = await get_dishes(db, limit=100)
    dishes = dishes_result[0]
    
    if not categories:
        return "Меню пока пусто."

    menu_parts = []
    for cat in categories:
        cat_dishes = [f"{d.name} ({d.price} сомони)" for d in dishes if d.category_id == cat.id]
        if cat_dishes:
            menu_parts.append(f"**{cat.name}**:\n" + ", ".join(cat_dishes))
    
    return "\n\n".join(menu_parts) if menu_parts else "Меню пока пусто."
