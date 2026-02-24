import asyncio
from app.core.database import AsyncSessionLocal
from app.tables.models import Table, Zone
from app.bookings.models import Booking
from app.users.models import User
from sqlalchemy import select

async def check_data():
    async with AsyncSessionLocal() as db:
        zones = (await db.execute(select(Zone))).scalars().all()
        print(f"Zones: {[(z.id, z.name) for z in zones]}")
        
        tables = (await db.execute(select(Table))).scalars().all()
        print(f"Total tables: {len(tables)}")
        if tables:
            print(f"Sample table: id={tables[0].id}, number={tables[0].number}, zone_id={tables[0].zone_id}, active={tables[0].is_active}")
            print(f"Zone IDs in tables: {set(t.zone_id for t in tables)}")

if __name__ == "__main__":
    asyncio.run(check_data())
