from typing import Optional, Tuple, Sequence
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from sqlalchemy.orm import selectinload

from .models import Dish, Category
from .schemas import DishCreate, DishUpdate, CategoryCreate


async def create_category(db: AsyncSession, category: CategoryCreate) -> Category:
    db_obj = Category(**category.model_dump())
    db.add(db_obj)
    await db.commit()
    await db.refresh(db_obj)
    return db_obj


async def get_categories(db: AsyncSession) -> Sequence[Category]:
    result = await db.execute(select(Category).order_by(Category.display_order))
    return result.scalars().all()


async def create_dish(db: AsyncSession, dish: DishCreate) -> Dish:
    db_obj = Dish(**dish.model_dump())
    db.add(db_obj)
    await db.commit()
    await db.refresh(db_obj)
    return db_obj


async def get_dish(db: AsyncSession, dish_id: int) -> Optional[Dish]:
    result = await db.execute(
        select(Dish)
        .options(selectinload(Dish.category))
        .where(Dish.id == dish_id)
    )
    return result.scalars().first()


async def get_dishes(
    db: AsyncSession,
    skip: int = 0,
    limit: int = 10,
    category_id: Optional[int] = None,
    in_stock: Optional[bool] = None
) -> Tuple[Sequence[Dish], int]:
    query = (
        select(Dish)
        .options(selectinload(Dish.category))
        .where(Dish.price.is_not(None))
    )

    if category_id:
        query = query.where(Dish.category_id == category_id)
    if in_stock is not None:
        query = query.where(Dish.is_available == in_stock)

    count_query = select(func.count()).select_from(query.subquery())
    total_result = await db.execute(count_query)
    total = total_result.scalar_one()

    query = query.order_by(Dish.image_url.is_(None), Dish.id).offset(skip).limit(limit)
    result = await db.execute(query)
    items = result.scalars().all()

    return items, total


async def update_dish(db: AsyncSession, dish_id: int, dish_update: DishUpdate) -> Optional[Dish]:
    db_dish = await get_dish(db, dish_id)
    if not db_dish:
        return None

    update_data = dish_update.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(db_dish, key, value)

    db.add(db_dish)
    await db.commit()
    await db.refresh(db_dish)
    return db_dish


async def delete_dish(db: AsyncSession, dish_id: int) -> bool:
    db_dish = await get_dish(db, dish_id)
    if not db_dish:
        return False

    await db.delete(db_dish)
    await db.commit()
    return True
