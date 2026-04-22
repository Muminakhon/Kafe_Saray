import asyncio
from sqlalchemy import func, select

from app.core.database import AsyncSessionLocal
from app.users.models import User, Role
from app.auth.security import get_password_hash

async def grant_admin_access(email: str):
    async with AsyncSessionLocal() as session:
        # 1. Fetch Admin Role ID
        stmt = select(Role).where(func.lower(Role.name) == "admin")
        admin_role = (await session.execute(stmt)).scalar_one_or_none()
        if not admin_role:
            print("Error: 'ADMIN' role not found in database.")
            return

        # 2. Check if user exists
        stmt = select(User).where(User.email == email)
        user = (await session.execute(stmt)).scalar_one_or_none()

        if user:
            # Update role
            user.role_id = admin_role.id
            print(f"User {email} found. Updated role to 'ADMIN' (ID: {admin_role.id}).")
        else:
            # Create new user
            temp_password = "student2025"
            new_user = User(
                email=email,
                hashed_password=get_password_hash(temp_password),
                full_name="Makhfirat Saidova",
                role_id=admin_role.id
            )
            session.add(new_user)
            print(f"User {email} not found. Created new account with 'ADMIN' role.")
            print(f"Temporary password: {temp_password}")

        await session.commit()
        print("Changes committed successfully.")

if __name__ == "__main__":
    email = "makhfiratsaidova77@gmail.com"
    asyncio.run(grant_admin_access(email))
