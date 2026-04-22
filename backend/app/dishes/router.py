from typing import Annotated, Optional, List
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.database import get_db
from ..auth.dependencies import get_current_admin_user
from . import schemas, crud

try:
    from fastapi_cache.decorator import cache
except ImportError:
    # No-op decorator if library not installed
    def cache(*args, **kwargs):
        return lambda func: func

router = APIRouter(prefix="/dishes", tags=["dishes"])
category_router = APIRouter(prefix="/categories", tags=["categories"])


@category_router.post("/", response_model=schemas.CategoryRead)
async def create_category(
    category: schemas.CategoryCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    current_admin=Depends(get_current_admin_user)
):
    return await crud.create_category(db, category)


@category_router.get("/", response_model=List[schemas.CategoryRead])
@cache(expire=600)
async def list_categories(db: Annotated[AsyncSession, Depends(get_db)]):
    return await crud.get_categories(db)


@router.post("/", response_model=schemas.DishResponse)
async def create_dish(
    dish: schemas.DishCreate,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    return await crud.create_dish(db, dish)


@router.get("/", response_model=schemas.PaginatedDishResponse)
@cache(expire=600)
async def list_dishes(
    db: Annotated[AsyncSession, Depends(get_db)],
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=1000),
    category_id: Optional[int] = None,
    in_stock: Optional[bool] = None
):
    skip = (page - 1) * size
    items, total = await crud.get_dishes(db, skip=skip, limit=size, category_id=category_id, in_stock=in_stock)
    return {"items": items, "total": total, "page": page, "size": size}


@router.put("/{dish_id}", response_model=schemas.DishResponse)
async def update_dish(
    dish_id: int,
    dish_update: schemas.DishUpdate,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    updated_dish = await crud.update_dish(db, dish_id, dish_update)
    if not updated_dish:
        raise HTTPException(status_code=404, detail="Dish not found")
    return updated_dish


@router.delete("/{dish_id}")
async def delete_dish(
    dish_id: int,
    db: Annotated[AsyncSession, Depends(get_db)],
    admin=Depends(get_current_admin_user)
):
    success = await crud.delete_dish(db, dish_id)
    if not success:
        raise HTTPException(status_code=404, detail="Dish not found")
    return {"message": "Dish deleted"}
