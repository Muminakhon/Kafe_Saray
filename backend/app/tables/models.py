import enum
from typing import List, Optional

from sqlalchemy import String, Integer, Boolean, ForeignKey, Enum, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class ZoneType(str, enum.Enum):
    VIP = "VIP"
    MAIN = "MAIN"
    TERRACE = "TERRACE"


class TableType(str, enum.Enum):
    STANDARD = "STANDARD"
    SOFA = "SOFA"
    VIP = "VIP"


class TableShape(str, enum.Enum):
    RECTANGLE = "RECTANGLE"
    ROUND = "ROUND"


class Zone(Base):
    __tablename__ = "zones"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String, unique=True)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    type: Mapped[ZoneType] = mapped_column(Enum(ZoneType), default=ZoneType.MAIN)

    tables: Mapped[List["Table"]] = relationship(
        back_populates="zone",
        cascade="all, delete-orphan",
        lazy="selectin"
    )


class Table(Base):
    __tablename__ = "tables"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    number: Mapped[str] = mapped_column(String, index=True)
    capacity: Mapped[int] = mapped_column(Integer, default=4)
    zone_id: Mapped[int] = mapped_column(ForeignKey("zones.id"))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)

    # Visual coordinates
    x: Mapped[int] = mapped_column(Integer, default=0)
    y: Mapped[int] = mapped_column(Integer, default=0)
    width: Mapped[int] = mapped_column(Integer, default=1)
    height: Mapped[int] = mapped_column(Integer, default=1)

    type: Mapped[TableType] = mapped_column(Enum(TableType), default=TableType.STANDARD)
    shape: Mapped[TableShape] = mapped_column(Enum(TableShape), default=TableShape.RECTANGLE)

    zone: Mapped["Zone"] = relationship(back_populates="tables")

    bookings: Mapped[List["Booking"]] = relationship(
        "Booking",
        back_populates="table",
        cascade="all, delete-orphan"
    )
