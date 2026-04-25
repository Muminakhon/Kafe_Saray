from typing import Sequence, Optional
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from .models import Zone, Table
from .schemas import ZoneCreate, TableCreate, TableUpdate


async def create_zone(db: AsyncSession, zone: ZoneCreate) -> Zone:
    db_obj = Zone(**zone.model_dump())
    db.add(db_obj)
    await db.commit()
    await db.refresh(db_obj)
    return db_obj


async def get_zones(db: AsyncSession) -> Sequence[Zone]:
    result = await db.execute(select(Zone))
    return result.scalars().all()


async def create_table(db: AsyncSession, table: TableCreate) -> Table:
    db_obj = Table(**table.model_dump())
    db.add(db_obj)
    await db.commit()
    await db.refresh(db_obj)
    return db_obj


async def get_tables(
    db: AsyncSession,
    zone_id: Optional[int] = None,
    active_only: bool = False
) -> Sequence[Table]:
    query = select(Table)
    if zone_id:
        query = query.where(Table.zone_id == zone_id)
    if active_only:
        query = query.where(Table.is_active.is_(True))

    result = await db.execute(query)
    return result.scalars().all()


async def get_table(db: AsyncSession, table_id: int) -> Optional[Table]:
    result = await db.execute(select(Table).where(Table.id == table_id))
    return result.scalars().first()


async def update_table(db: AsyncSession, table_id: int, update_data: TableUpdate) -> Optional[Table]:
    db_table = await get_table(db, table_id)
    if not db_table:
        return None

    for k, v in update_data.model_dump(exclude_unset=True).items():
        setattr(db_table, k, v)

    db.add(db_table)
    await db.commit()
    await db.refresh(db_table)
    return db_table


async def delete_table(db: AsyncSession, table_id: int) -> bool:
    db_table = await get_table(db, table_id)
    if not db_table:
        return False

    await db.delete(db_table)
    await db.commit()
    return True
