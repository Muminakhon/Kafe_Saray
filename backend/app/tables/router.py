from datetime import datetime
from typing import Annotated, List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.database import get_db
from ..auth.dependencies import get_current_admin_user, get_current_active_user
from . import schemas, crud

try:
    from fastapi_cache.decorator import cache
except ImportError:
    # No-op decorator if library not installed
    def cache(*args, **kwargs):
        return lambda func: func

router = APIRouter(prefix="/tables", tags=["tables"])
zone_router = APIRouter(prefix="/zones", tags=["zones"])


@zone_router.post("/", response_model=schemas.ZoneRead)
async def create_zone(
    zone: schemas.ZoneCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await crud.create_zone(db, zone)


@zone_router.get("/", response_model=List[schemas.ZoneRead])
@cache(expire=300)
async def list_zones(db: Annotated[AsyncSession, Depends(get_db)]):
    return await crud.get_zones(db)


@router.post("/", response_model=schemas.TableRead)
async def create_table(
    table: schemas.TableCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await crud.create_table(db, table)


@router.get("/", response_model=List[schemas.TableRead])
@cache(expire=300)
async def list_tables(
    db: Annotated[AsyncSession, Depends(get_db)],
    user=Depends(get_current_active_user),
    zone_id: Optional[int] = None
):
    return await crud.get_tables(db, zone_id)


@router.get("/availability", response_model=List[schemas.TableAvailability])
async def get_tables_with_availability(
    db: Annotated[AsyncSession, Depends(get_db)],
    time: Annotated[Optional[datetime], Query()] = None,
    duration: Annotated[int, Query(gt=0)] = 120,
    guest_count: Annotated[Optional[int], Query(ge=1)] = None
):
    from ..bookings.service import check_availability
    from .crud import get_tables
    
    if not time:
        time = datetime.utcnow()
    
    tables = await get_tables(db, active_only=True)
    result = []
    
    for t in tables:
        has_capacity = guest_count is None or t.capacity >= guest_count
        available = has_capacity and await check_availability(db, t.id, time, duration)
        result.append({
            "id": t.id,
            "number": t.number,
            "capacity": t.capacity,
            "zone_id": t.zone_id,
            "is_active": t.is_active,
            "x": t.x,
            "y": t.y,
            "width": t.width,
            "height": t.height,
            "type": t.type.value if hasattr(t.type, "value") else t.type,
            "shape": t.shape.value if hasattr(t.shape, "value") else t.shape,
            "is_available": available
        })
        
    return result


@router.put("/{table_id}", response_model=schemas.TableRead)
async def update_table(
    table_id: int,
    table_update: schemas.TableUpdate,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    updated = await crud.update_table(db, table_id, table_update)
    if not updated:
        raise HTTPException(404, "Table not found")
    return updated


@router.delete("/{table_id}")
async def delete_table(
    table_id: int,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    if await crud.delete_table(db, table_id):
        return {"message": "Table deleted"}
    raise HTTPException(404, "Table not found")
