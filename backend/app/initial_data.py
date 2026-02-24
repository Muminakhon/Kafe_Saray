import asyncio
import logging

from app.core.database import async_session_maker, engine
from app.users.models import Role, User
from app.users.crud import get_user_by_email, create_user
from app.users.schemas import UserCreate
from app.tables.models import Zone, Table
from app.dishes.models import Category, Dish
from app.models import SiteSetting
from app.core.config import settings

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

async def init_db():
    async with async_session_maker() as session:
        # 1. Create Roles
        roles = ["USER", "ADMIN", "STAFF"]
        for role_name in roles:
            result = await session.execute(
                f"SELECT * FROM roles WHERE name = '{role_name}'" 
            ) # Simplified raw SQL for quick check or use select stmt
            # Better use ORM
            from sqlalchemy import select
            stmt = select(Role).where(Role.name == role_name)
            existing_role = (await session.execute(stmt)).scalar_one_or_none()
            
            if not existing_role:
                new_role = Role(name=role_name)
                session.add(new_role)
                logger.info(f"Created role: {role_name}")
        
        await session.commit()

        # 2. Create Admin User
        admin_email = "admin@example.com"
        admin = await get_user_by_email(session, admin_email)
        if not admin:
            admin_in = UserCreate(
                email=admin_email,
                password="admin",
                full_name="Admin User",
                role_id=2 # Assuming ID 2 is ADMIN based on insertion order usually, but safer to query
            )
            # Fetch ADMIN role id
            stmt = select(Role).where(Role.name == "ADMIN")
            admin_role = (await session.execute(stmt)).scalar_one_or_none()
            if admin_role:
                admin_in.role_id = admin_role.id # type: ignore
                # Modify Create User logic slightly or just create model directly if crud enforces role_id=1
                # Crud create_user defaults to role_id=1. 
                # Let's create manually
                from app.auth.security import get_password_hash
                db_user = User(
                    email=admin_in.email,
                    hashed_password=get_password_hash(admin_in.password),
                    full_name=admin_in.full_name,
                    role_id=admin_role.id,
                    is_active=True
                )
                session.add(db_user)
                await session.commit()
                logger.info(f"Created admin user: {admin_email}")

        # 3. Create Zones
        zones = [
            {"name": "Main Hall", "type": "MAIN", "description": "General seating area"},
            {"name": "VIP Room", "type": "VIP", "description": "Private room for events"},
            {"name": "Terrace", "type": "TERRACE", "description": "Outdoor seating with view"},
        ]
        for z in zones:
            stmt = select(Zone).where(Zone.name == z["name"])
            existing = (await session.execute(stmt)).scalar_one_or_none()
            if not existing:
                session.add(Zone(**z))
        await session.commit()

        # 4. Create Tables (Example)
        # Fetch Main Hall
        stmt = select(Zone).where(Zone.name == "Main Hall")
        main_hall = (await session.execute(stmt)).scalar_one_or_none()
        if main_hall:
           # Check if tables exist
           stmt = select(Table).where(Table.zone_id == main_hall.id)
           tables = (await session.execute(stmt)).scalars().all()
           if not tables:
               for i in range(1, 6):
                   session.add(Table(number=i, capacity=4, zone_id=main_hall.id))
               logger.info("Created 5 tables in Main Hall")
               await session.commit()

        # 5. Create Categories
        categories = ["Appetizers", "Main Course", "Desserts", "Drinks"]
        for i, cat_name in enumerate(categories):
            stmt = select(Category).where(Category.name == cat_name)
            existing = (await session.execute(stmt)).scalar_one_or_none()
            if not existing:
                session.add(Category(name=cat_name, display_order=i))
        await session.commit()
        
        # 6. Create Dishes
        # Fetch Appetizers
        stmt = select(Category).where(Category.name == "Appetizers")
        appetizers = (await session.execute(stmt)).scalar_one_or_none()
        if appetizers:
             stmt = select(Dish).where(Dish.name == "Bruschetta")
             if not (await session.execute(stmt)).scalar_one_or_none():
                 session.add(Dish(
                     name="Bruschetta",
                     description="Grilled bread rubbed with garlic and topped with olive oil and salt.",
                     price=8.50,
                     category_id=appetizers.id,
                     is_available=True,
                     image_url="https://images.unsplash.com/photo-1572695157363-bc31c5d55b80?auto=format&fit=crop&w=500&q=60"
                 ))

        # Fetch Main Course
        stmt = select(Category).where(Category.name == "Main Course")
        main_course = (await session.execute(stmt)).scalar_one_or_none()
        if main_course:
             stmt = select(Dish).where(Dish.name == "Grilled Salmon")
             if not (await session.execute(stmt)).scalar_one_or_none():
                 session.add(Dish(
                     name="Grilled Salmon",
                     description="Fresh Atlantic salmon with roasted vegetables.",
                     price=22.00,
                     category_id=main_course.id,
                     is_available=True,
                     image_url="https://images.unsplash.com/photo-1467003909585-2f8a7270028d?auto=format&fit=crop&w=500&q=60"
                 ))
        
        # 7. Create Site Settings
        settings_data = [
            {"key": "site_title", "value": "Saray", "description": "Заголовок сайта в браузере"},
            {"key": "hero_title", "value": "Saray", "description": "Главный заголовок на главном экране"},
            {"key": "footer_text", "value": "Окунитесь в атмосферу настоящего Востока. Мы готовим блюда турецкой кухни с любовью, качеством и традициями.", "description": "Текст о нас в футере"},
            {"key": "contact_address", "value": "20-й микрорайон, 78, Худжанд", "description": "Адрес в контактах"},
            {"key": "contact_phone", "value": "+992 93 444 77 30", "description": "Телефон в контактах"},
            {"key": "contact_email", "value": "info@cafesaray.tj", "description": "Email в контактах"},
            {"key": "about_highlight", "value": "Saray — это место, где восточное гостеприимство встречается с настоящей турецкой кухней. Мы создаём атмосферу уюта, вкуса и тепла в самом сердце Худжанда.", "description": "Главный текст в секции О нас"},
            {"key": "about_light", "value": "Наши повара используют только свежие ингредиенты и традиционные рецепты. Каждое блюдо готовится с любовью, будь то сочный шашлык, ароматный плов или нежнейшая пахлава.", "description": "Дополнительный текст в секции О нас"},
        ]
        for s in settings_data:
            stmt = select(SiteSetting).where(SiteSetting.key == s["key"])
            existing = (await session.execute(stmt)).scalar_one_or_none()
            if not existing:
                session.add(SiteSetting(**s))
        
        await session.commit()
        logger.info("Initial data seeded successfully.")

async def main():
    await init_db()

if __name__ == "__main__":
    asyncio.run(main())
