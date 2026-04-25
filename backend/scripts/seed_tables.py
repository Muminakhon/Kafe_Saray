import asyncio

from sqlalchemy import delete

from app.core.database import AsyncSessionLocal
from app.tables.models import Table, TableType, Zone, ZoneType


async def seed_data() -> None:
    async with AsyncSessionLocal() as db:
        await db.execute(delete(Table))
        await db.execute(delete(Zone))
        await db.commit()

        main_hall = Zone(name="Зал", type=ZoneType.MAIN)
        terrace = Zone(name="Терраса", type=ZoneType.TERRACE)
        db.add_all([main_hall, terrace])
        await db.commit()
        await db.refresh(main_hall)
        await db.refresh(terrace)

        tables: list[Table] = []

        for i in range(5):
            tables.append(Table(number=str(30 + i), zone_id=terrace.id, x=0, y=i * 100, type=TableType.STANDARD, capacity=4))
            tables.append(Table(number=str(35 + i), zone_id=terrace.id, x=150, y=i * 100, type=TableType.STANDARD, capacity=4))

        for i in range(5):
            tables.append(Table(number=str(40 + i), zone_id=terrace.id, x=350, y=i * 100, type=TableType.SOFA, capacity=6))
            tables.append(Table(number=str(45 + i), zone_id=terrace.id, x=500, y=i * 100, type=TableType.SOFA, capacity=6))

        for i in range(5):
            tables.append(Table(number=str(1 + i), zone_id=main_hall.id, x=0, y=i * 100, type=TableType.SOFA, capacity=6))

        for i in range(3):
            tables.append(Table(number=str(6 + i), zone_id=main_hall.id, x=150, y=i * 100, type=TableType.STANDARD, capacity=4))
            tables.append(Table(number=str(9 + i), zone_id=main_hall.id, x=250, y=i * 100, type=TableType.STANDARD, capacity=4))

        for i in range(4):
            tables.append(Table(number=str(12 + i), zone_id=main_hall.id, x=400, y=i * 100, type=TableType.STANDARD, capacity=4))

        for i in range(4):
            tables.append(Table(number=str(16 + i), zone_id=main_hall.id, x=550, y=i * 100, type=TableType.SOFA, capacity=6))

        for i in range(3):
            tables.append(Table(number=str(20 + i), zone_id=main_hall.id, x=700, y=i * 100, type=TableType.SOFA, capacity=6))
            tables.append(Table(number=str(23 + i), zone_id=main_hall.id, x=800, y=i * 100, type=TableType.STANDARD, capacity=4))

        tables.append(Table(number="26", zone_id=main_hall.id, x=950, y=100, type=TableType.STANDARD, capacity=4))
        tables.append(Table(number="27", zone_id=main_hall.id, x=950, y=200, type=TableType.STANDARD, capacity=4))
        tables.append(Table(number="28", zone_id=main_hall.id, x=950, y=300, type=TableType.STANDARD, capacity=4))
        tables.append(Table(number="29", zone_id=main_hall.id, x=950, y=0, type=TableType.SOFA, capacity=6))

        for i in range(5):
            tables.append(Table(number=f"Доп {i + 1}", zone_id=main_hall.id, x=1150, y=i * 100, type=TableType.STANDARD, capacity=2))

        db.add_all(tables)
        await db.commit()
        print(f"Successfully seeded {len(tables)} tables across 2 zones.")


if __name__ == "__main__":
    asyncio.run(seed_data())
