import asyncio
from app.core.database import AsyncSessionLocal
from app.users.models import User
from sqlalchemy import select
from app.auth.security import get_password_hash

async def check_and_fix():
    print("Checking database...")
    async with AsyncSessionLocal() as session:
        email = "makhfiratsaidova77@gmail.com"
        stmt = select(User).where(User.email == email)
        result = await session.execute(stmt)
        user = result.scalar_one_or_none()
        
        if user:
            print(f"User {email} found.")
            user.hashed_password = get_password_hash("student2025")
            await session.commit()
            print("Password successfully reset to 'student2025'.")
        else:
            print("User not found! Please run grant_admin.py first.")

if __name__ == "__main__":
    asyncio.run(check_and_fix())
