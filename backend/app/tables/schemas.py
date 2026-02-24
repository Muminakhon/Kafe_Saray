from pydantic import BaseModel
from typing import Optional, List
from .models import ZoneType


class ZoneBase(BaseModel):
    name: str
    description: Optional[str] = None
    type: ZoneType = ZoneType.MAIN


class ZoneCreate(ZoneBase):
    pass


class ZoneRead(ZoneBase):
    id: int

    class Config:
        from_attributes = True


class TableBase(BaseModel):
    number: str
    capacity: int = 2
    zone_id: int
    is_active: bool = True

    x: int = 0
    y: int = 0
    width: int = 1
    height: int = 1
    type: str = "STANDARD"
    shape: str = "RECTANGLE"


class TableCreate(TableBase):
    pass


class TableUpdate(BaseModel):
    number: Optional[str] = None
    capacity: Optional[int] = None
    zone_id: Optional[int] = None
    is_active: Optional[bool] = None

    x: Optional[int] = None
    y: Optional[int] = None
    width: Optional[int] = None
    height: Optional[int] = None


class TableRead(TableBase):
    id: int
    zone: Optional[ZoneRead] = None

    class Config:
        from_attributes = True


class TableAvailability(TableBase):
    id: int
    is_available: bool

    class Config:
        from_attributes = True
