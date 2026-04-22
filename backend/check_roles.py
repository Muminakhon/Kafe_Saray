import asyncio
from app.core.database import AsyncSessionLocal
from app.users.models import Role, User
from sqlalchemy import select

async def check_roles():
    async with AsyncSessionLocal() as session:
        stmt = select(Role)
        result = await session.execute(stmt)
        roles = result.scalars().all()
        print("ROLES:")
        for role in roles:
            print(f"ID: {role.id}, Name: {role.name}")
        
        stmt = select(User)
        result = await session.execute(stmt)
        users = result.scalars().all()
        print("\nUSERS:")
        for user in users:
            print(f"ID: {user.id}, Email: {user.email}, Role ID: {user.role_id}")

if __name__ == "__main__":
    asyncio.run(check_roles())
