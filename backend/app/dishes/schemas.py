from pydantic import BaseModel
from typing import Optional, List


class CategoryBase(BaseModel):
    name: str
    display_order: int = 0


class CategoryCreate(CategoryBase):
    pass


class CategoryRead(CategoryBase):
    id: int

    class Config:
        from_attributes = True


class DishBase(BaseModel):
    name: str
    description: Optional[str] = None
    price: float
    image_url: Optional[str] = None
    is_available: bool = True
    category_id: Optional[int] = None


class DishCreate(DishBase):
    pass


class DishUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    price: Optional[float] = None
    image_url: Optional[str] = None
    is_available: Optional[bool] = None
    category_id: Optional[int] = None


class DishResponse(DishBase):
    id: int
    category: Optional[CategoryRead] = None

    class Config:
        from_attributes = True


class PaginatedDishResponse(BaseModel):
    items: List[DishResponse]
    total: int
    page: int
    size: int
