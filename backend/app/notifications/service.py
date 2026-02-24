from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from .models import Notification


async def create_notification(db: AsyncSession, user_id: int, message: str):
    notif = Notification(user_id=user_id, message=message)
    db.add(notif)
    await db.commit()


async def get_my_notifications(db: AsyncSession, user_id: int):
    result = await db.execute(
        select(Notification).where(Notification.user_id == user_id).order_by(Notification.created_at.desc())
    )
    return result.scalars().all()


async def mark_as_read(db: AsyncSession, notification_id: int, user_id: int):
    result = await db.execute(
        select(Notification).where(Notification.id == notification_id, Notification.user_id == user_id)
    )
    notif = result.scalars().first()
    if notif:
        notif.is_read = True
        await db.commit()
        return True
    return False


async def mark_all_as_read(db: AsyncSession, user_id: int):
    notifs = await get_my_notifications(db, user_id)
    for n in notifs:
        n.is_read = True
    await db.commit()
