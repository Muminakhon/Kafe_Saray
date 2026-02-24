from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import Dict

from ..core.database import get_db
from ..models import SiteSetting

router = APIRouter()

@router.get("/", response_model=Dict[str, str])
async def get_settings(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(SiteSetting))
    settings = result.scalars().all()
    return {s.key: s.value for s in settings}
