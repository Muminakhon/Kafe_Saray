from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from pathlib import Path
from starlette.middleware.sessions import SessionMiddleware

from .admin import setup_admin
from .ai.router import router as ai_router
from .ai.websocket import router as ai_ws_router
from .auth import router as auth_router
from .bookings import router as bookings_router
from .bookings.websocket import router as bookings_ws_router
from .core.config import settings
from .core.database import Base, engine
from .core.settings_router import router as settings_router
from .dishes import router as dishes_router
from .notifications import router as notifications_router
from .orders import router as orders_router
from .tables import router as tables_router
from .users import router as users_router

app = FastAPI(
    title=settings.PROJECT_NAME,
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
)

BASE_DIR = Path(__file__).resolve().parent
app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")

app.add_middleware(SessionMiddleware, secret_key="SUPER_SECRET_ADMIN_KEY_CHANGE_ME")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

setup_admin(app)


@app.on_event("startup")
async def startup() -> None:
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    try:
        from fastapi_cache import FastAPICache
        from fastapi_cache.backends.inmemory import InMemoryBackend
        from fastapi_cache.backends.redis import RedisBackend
        import redis.asyncio as redis

        try:
            pool = redis.ConnectionPool.from_url("redis://localhost", encoding="utf8", decode_responses=True)
            redis_client = redis.Redis(connection_pool=pool)
            await redis_client.ping()
            FastAPICache.init(RedisBackend(redis_client), prefix="fastapi-cache")
            print("FastAPICache initialized with Redis")
        except Exception as e:
            print(f"Redis not available, falling back to InMemoryBackend: {str(e)}")
            FastAPICache.init(InMemoryBackend(), prefix="fastapi-cache")
    except ImportError:
        print("FastAPICache library not found. Caching is disabled.")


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
app.include_router(ai_ws_router)
app.include_router(bookings_ws_router)
app.include_router(settings_router, prefix=f"{settings.API_V1_STR}/settings", tags=["settings"])


@app.get("/")
def read_root() -> dict[str, str]:
    return {"message": "Welcome to Kafe API"}
