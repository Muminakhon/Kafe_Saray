from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from .models import User, Role
from .schemas import UserCreate
from ..auth.security import get_password_hash


async def get_user_by_email(db: AsyncSession, email: str) -> User | None:
    result = await db.execute(select(User).where(User.email == email))
    return result.scalars().first()


async def get_role_by_name(db: AsyncSession, name: str) -> Role | None:
    result = await db.execute(select(Role).where(Role.name == name))
    return result.scalars().first()


async def create_user(db: AsyncSession, user: UserCreate) -> User:
    hashed_password = get_password_hash(user.password)

    default_role = await get_role_by_name(db, "USER")

    db_user = User(
        email=user.email,
        hashed_password=hashed_password,
        full_name=user.full_name,
        phone_number=user.phone_number,
        role_obj=default_role
    )

    db.add(db_user)
    await db.commit()
    await db.refresh(db_user)
    return db_user
