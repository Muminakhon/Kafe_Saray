from starlette.requests import Request
import os
from sqladmin import Admin, ModelView
from sqladmin.authentication import AuthenticationBackend

from sqlalchemy import select

from .core.database import engine, AsyncSessionLocal
from .users.models import User
from .dishes.models import Dish, Category
from .tables.models import Table, Zone
from .orders.models import Order, OrderItem
from .bookings.models import Booking
from .models import SiteSetting

from .auth.security import verify_password

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# -------------------------------
# AUTH BACKEND (Login / Logout)
# -------------------------------
class AdminAuth(AuthenticationBackend):
    async def login(self, request: Request) -> bool:
        form = await request.form()
        print("FORM:", dict(form))

        email = form.get("email") or form.get("username")
        password = form.get("password")

        if not email or not password:
            return False

        async with AsyncSessionLocal() as session:
            result = await session.execute(select(User).where(User.email == email))
            user = result.scalar_one_or_none()

            if not user:
                return False

            if not verify_password(password, user.hashed_password):
                return False

            # Доступ только админу
            if user.role_id != 1:
                return False

        request.session.update({"admin_user": user.email})
        return True

    async def logout(self, request: Request) -> bool:
        request.session.clear()
        return True

    async def authenticate(self, request: Request):
        user = request.session.get("admin_user")
        if not user:
            return None
        return user


authentication_backend = AdminAuth(secret_key="SUPER_SECRET_ADMIN_KEY_CHANGE_ME")


# -------------------------------
# MODELS ADMIN VIEW
# -------------------------------
class UserAdmin(ModelView, model=User):
    name = "Пользователь"
    name_plural = "Пользователи"

    column_list = [
        User.id,
        User.email,
        User.full_name,
        User.phone_number,
        User.role_id,
        User.created_at,
    ]

    column_labels = {
        User.id: "ID",
        User.email: "Email",
        User.full_name: "ФИО",
        User.phone_number: "Телефон",
        User.role_id: "Роль",
        User.created_at: "Дата регистрации",
    }


# -------------------------------
# CATEGORIES
# -------------------------------
class CategoryAdmin(ModelView, model=Category):
    name = "Категория"
    name_plural = "Категории"

    column_list = [Category.id, Category.name, Category.display_order]

    column_labels = {
        Category.id: "ID",
        Category.name: "Название категории",
        Category.display_order: "Порядок",
    }


# -------------------------------
# DISHES
# -------------------------------
class DishAdmin(ModelView, model=Dish):
    name = "Блюдо"
    name_plural = "Блюда"

    column_list = [
        Dish.id,
        Dish.name,
        Dish.description,
        Dish.price,
        Dish.is_available,
        Dish.category_id,
    ]

    column_labels = {
        Dish.id: "ID",
        Dish.name: "Название",
        Dish.description: "Описание",
        Dish.price: "Цена",
        Dish.is_available: "Доступно",
        Dish.category_id: "Категория",
    }


# -------------------------------
# ZONES
# -------------------------------
class ZoneAdmin(ModelView, model=Zone):
    name = "Зона"
    name_plural = "Зоны"

    column_list = [Zone.id, Zone.name, Zone.type]

    column_labels = {
        Zone.id: "ID",
        Zone.name: "Название зоны",
        Zone.type: "Тип зоны",
    }


# -------------------------------
# TABLES
# -------------------------------
class TableAdmin(ModelView, model=Table):
    name = "Стол"
    name_plural = "Столы"

    column_list = [
        Table.id,
        Table.number,
        Table.capacity,
        Table.zone_id,
        Table.type,
        Table.shape,
        Table.is_active,
    ]

    column_labels = {
        Table.id: "ID",
        Table.number: "Номер стола",
        Table.capacity: "Количество мест",
        Table.zone_id: "Зона",
        Table.type: "Тип стола",
        Table.shape: "Форма",
        Table.is_active: "Активен",
    }


# -------------------------------
# BOOKINGS
# -------------------------------
class BookingAdmin(ModelView, model=Booking):
    name = "Бронь"
    name_plural = "Брони"

    column_list = [
        Booking.id,
        Booking.user_id,
        Booking.table_id,
        Booking.booking_time,
        Booking.duration_minutes,
        Booking.guest_count,
        Booking.status,
    ]

    column_labels = {
        Booking.id: "ID",
        Booking.user_id: "Пользователь",
        Booking.table_id: "Стол",
        Booking.booking_time: "Время брони",
        Booking.duration_minutes: "Длительность (мин)",
        Booking.guest_count: "Количество гостей",
        Booking.status: "Статус",
    }


# -------------------------------
# ORDERS
# -------------------------------
class OrderAdmin(ModelView, model=Order):
    name = "Заказ"
    name_plural = "Заказы"

    column_list = [
        Order.id,
        Order.user_id,
        Order.table_id,
        Order.total_amount,
        Order.status,
        Order.created_at,
    ]

    column_labels = {
        Order.id: "ID",
        Order.user_id: "Пользователь",
        Order.table_id: "Стол",
        Order.total_amount: "Сумма заказа",
        Order.status: "Статус",
        Order.created_at: "Дата создания",
    }


# -------------------------------
# ORDER ITEMS
# -------------------------------
class OrderItemAdmin(ModelView, model=OrderItem):
    name = "Позиция заказа"
    name_plural = "Позиции заказа"

    column_list = [
        OrderItem.id,
        OrderItem.order_id,
        OrderItem.dish_id,
        OrderItem.quantity,
        OrderItem.unit_price,
    ]

    column_labels = {
        OrderItem.id: "ID",
        OrderItem.order_id: "Заказ",
        OrderItem.dish_id: "Блюдо",
        OrderItem.quantity: "Количество",
        OrderItem.unit_price: "Цена за 1 шт",
    }


# -------------------------------
# SITE SETTINGS
# -------------------------------
class SiteSettingAdmin(ModelView, model=SiteSetting):
    name = "Настройка сайта"
    name_plural = "Настройки сайта"

    column_list = [SiteSetting.id, SiteSetting.key, SiteSetting.value, SiteSetting.description]

    column_labels = {
        SiteSetting.id: "ID",
        SiteSetting.key: "Ключ (тех.)",
        SiteSetting.value: "Значение",
        SiteSetting.description: "Описание для админа",
    }


# -------------------------------
# INIT ADMIN FUNCTION
# -------------------------------
def setup_admin(app):
    admin = Admin(
        app,
        engine,
        authentication_backend=authentication_backend,
        templates_dir=os.path.join(BASE_DIR, "templates")

    )

    admin.add_view(UserAdmin)
    admin.add_view(CategoryAdmin)
    admin.add_view(DishAdmin)
    admin.add_view(ZoneAdmin)
    admin.add_view(TableAdmin)
    admin.add_view(BookingAdmin)
    admin.add_view(OrderAdmin)
    admin.add_view(OrderItemAdmin)
    admin.add_view(SiteSettingAdmin)
