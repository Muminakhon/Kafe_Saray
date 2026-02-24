

from datetime import datetime, timedelta
from typing import Optional
from jose import jwt
from passlib.context import CryptContext

from ..core.config import settings

pwd_context = CryptContext(schemes=["pbkdf2_sha256"], deprecated="auto")



def _bcrypt_safe(password: str) -> str:
    # bcrypt принимает максимум 72 bytes
    b = password.encode("utf-8")
    b = b[:72]
    s = b.decode("utf-8", errors="ignore")

    # на всякий случай повторно режем, если после decode снова стало больше 72 bytes
    while len(s.encode("utf-8")) > 72:
        s = s[:-1]

    return s


def get_password_hash(password: str) -> str:
    safe_password = _bcrypt_safe(password)
    return pwd_context.hash(safe_password)


def verify_password(plain_password: str, hashed_password: str) -> bool:
    safe_password = _bcrypt_safe(plain_password)
    return pwd_context.verify(safe_password, hashed_password)




def create_access_token(data: dict, expires_delta: Optional[timedelta] = None) -> str:
    to_encode = data.copy()

    expire = datetime.utcnow() + (expires_delta or timedelta(minutes=15))
    to_encode.update({"exp": expire})

    return jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)
