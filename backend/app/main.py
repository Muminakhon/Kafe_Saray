#from dotenv import load_dotenv
#load_dotenv()

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from starlette.middleware.sessions import SessionMiddleware
from pydantic import BaseModel
from datetime import date, time
import psycopg2
from fastapi.staticfiles import StaticFiles
from .admin import setup_admin
from .core.config import settings
from .core.database import engine, Base
from fastapi.staticfiles import StaticFiles

from .auth import router as auth_router
from .users import router as users_router
from .dishes import router as dishes_router
from .tables import router as tables_router
from .bookings import router as bookings_router
from .orders import router as orders_router
from .notifications import router as notifications_router
from .ai.router import router as ai_router
from .core.settings_router import router as settings_router




app = FastAPI(
    title=settings.PROJECT_NAME,
    openapi_url=f"{settings.API_V1_STR}/openapi.json"
)
app.mount("/static", StaticFiles(directory="app/static"), name="static")
# SESSION (для админки)
app.add_middleware(SessionMiddleware, secret_key="SUPER_SECRET_ADMIN_KEY_CHANGE_ME")


# CORS (чтобы фронт мог обращаться к API)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Подключаем админку

setup_admin(app)



# ==========================
# DB CONFIG (psycopg2)
# ==========================
DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "database": "DIPLOM",
    "user": "postgres",
    "password": "твой_пароль"   # <-- замени на свой пароль
}


# ==========================
# RESERVATION SCHEMA
# ==========================
class ReservationRequest(BaseModel):
    customer_name: str
    phone: str | None = None
    reservation_date: date
    reservation_time: time
    guests_count: int


# ==========================
# FIND FREE TABLE
# ==========================
def get_free_table(res_date, res_time, guests_count):
    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()

    cur.execute("""
        SELECT t.id
        FROM tables t
        WHERE t.capacity >= %s
        AND t.is_active = true
        AND t.id NOT IN (
            SELECT r.table_id
            FROM reservations r
            WHERE r.reservation_date = %s
            AND r.reservation_time = %s
            AND r.status = 'booked'
        )
        ORDER BY t.capacity ASC
        LIMIT 1;
    """, (guests_count, res_date, res_time))

    row = cur.fetchone()

    cur.close()
    conn.close()

    if row:
        return row[0]

    return None


# ==========================
# CREATE RESERVATION
# ==========================
@app.post("/reserve")
def reserve_table(req: ReservationRequest):
    table_id = get_free_table(req.reservation_date, req.reservation_time, req.guests_count)

    if not table_id:
        raise HTTPException(status_code=400, detail="Нет свободных столиков на это время")

    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()

    cur.execute("""
        INSERT INTO reservations (customer_name, phone, reservation_date, reservation_time, guests_count, table_id)
        VALUES (%s, %s, %s, %s, %s, %s)
        RETURNING reservation_id;
    """, (
        req.customer_name,
        req.phone,
        req.reservation_date,
        req.reservation_time,
        req.guests_count,
        table_id
    ))

    reservation_id = cur.fetchone()[0]
    conn.commit()

    cur.close()
    conn.close()

    return {
        "message": "Бронь успешно создана",
        "reservation_id": reservation_id,
        "table_id": table_id
    }


# ==========================
# GET ALL RESERVATIONS
# ==========================
@app.get("/reservations")
def get_reservations():
    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()

    cur.execute("""
        SELECT reservation_id, customer_name, phone, reservation_date, reservation_time, guests_count, table_id, status
        FROM reservations
        ORDER BY reservation_date DESC, reservation_time DESC;
    """)

    rows = cur.fetchall()

    cur.close()
    conn.close()

    result = []
    for r in rows:
        result.append({
            "reservation_id": r[0],
            "customer_name": r[1],
            "phone": r[2],
            "reservation_date": str(r[3]),
            "reservation_time": str(r[4]),
            "guests_count": r[5],
            "table_id": r[6],
            "status": r[7]
        })

    return result


# ==========================
# STARTUP EVENT
# ==========================
@app.on_event("startup")
async def startup():
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)


# ==========================
# INCLUDE ROUTERS
# ==========================
app.include_router(auth_router.router, prefix=settings.API_V1_STR)
app.include_router(users_router.router, prefix=settings.API_V1_STR)

app.include_router(dishes_router.router, prefix=settings.API_V1_STR)
app.include_router(dishes_router.category_router, prefix=settings.API_V1_STR)

app.include_router(tables_router.router, prefix=settings.API_V1_STR)
app.include_router(tables_router.zone_router, prefix=settings.API_V1_STR)

app.include_router(bookings_router.router, prefix=settings.API_V1_STR)
app.include_router(orders_router.router, prefix=settings.API_V1_STR)
app.include_router(notifications_router.router, prefix=settings.API_V1_STR)
app.include_router(ai_router, prefix=settings.API_V1_STR)
app.include_router(settings_router, prefix=f"{settings.API_V1_STR}/settings", tags=["settings"])



@app.get("/")
def read_root():
    return {"message": "Welcome to Kafe API"}
