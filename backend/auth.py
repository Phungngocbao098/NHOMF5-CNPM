"""
SCRUM-75: Triển khai JWT Authentication
- Tạo / verify Access Token (15 phút)
- Tạo / verify Refresh Token (7 ngày)
- Hash mật khẩu với bcrypt
- Middleware xác thực Bearer token
"""
import hashlib
from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from jose import JWTError, jwt
from passlib.context import CryptContext
from sqlalchemy.orm import Session

from database import get_db, UserDB, RefreshTokenDB
from models import TokenData

# ─── Cấu hình ───────────────────────────────────────────────
SECRET_KEY = "PHARMA_LOOKUP_SECRET_KEY_CHANGE_IN_PRODUCTION_2024"  # Thay bằng env var khi deploy
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 15       # Access token ngắn hạn
REFRESH_TOKEN_EXPIRE_DAYS = 7          # Refresh token dài hạn

# ─── Công cụ ────────────────────────────────────────────────
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
bearer_scheme = HTTPBearer()


# ─── Password Utils ──────────────────────────────────────────

def hash_password(plain_password: str) -> str:
    """Hash mật khẩu với bcrypt"""
    return pwd_context.hash(plain_password)


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Kiểm tra mật khẩu với hash đã lưu"""
    return pwd_context.verify(plain_password, hashed_password)


# ─── JWT Token Utils ─────────────────────────────────────────

def create_access_token(user_id: int, username: str, role: str) -> str:
    """
    Tạo JWT Access Token (15 phút)
    Payload: sub (user_id), username, role, type=access, exp
    """
    expire = datetime.now(timezone.utc) + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    payload = {
        "sub": str(user_id),
        "username": username,
        "role": role,
        "type": "access",
        "exp": expire,
        "iat": datetime.now(timezone.utc),
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


def create_refresh_token(user_id: int, username: str, role: str) -> str:
    """
    Tạo JWT Refresh Token (7 ngày)
    Payload: sub, username, role, type=refresh, exp
    """
    expire = datetime.now(timezone.utc) + timedelta(days=REFRESH_TOKEN_EXPIRE_DAYS)
    payload = {
        "sub": str(user_id),
        "username": username,
        "role": role,
        "type": "refresh",
        "exp": expire,
        "iat": datetime.now(timezone.utc),
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


def decode_token(token: str) -> TokenData:
    """
    Giải mã và xác thực JWT token.
    Raise HTTPException 401 nếu token không hợp lệ hoặc hết hạn.
    """
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Token không hợp lệ hoặc đã hết hạn",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id: str = payload.get("sub")
        username: str = payload.get("username")
        role: str = payload.get("role")
        token_type: str = payload.get("type")

        if not user_id or not username:
            raise credentials_exception

        return TokenData(
            user_id=int(user_id),
            username=username,
            role=role,
            token_type=token_type
        )
    except JWTError:
        raise credentials_exception


def _hash_token_for_storage(token: str) -> str:
    """Hash refresh token trước khi lưu DB (bảo mật)"""
    return hashlib.sha256(token.encode()).hexdigest()


def store_refresh_token(db: Session, user_id: int, refresh_token: str) -> None:
    """Lưu refresh token vào DB (đã hash)"""
    token_hash = _hash_token_for_storage(refresh_token)
    expire = datetime.now(timezone.utc) + timedelta(days=REFRESH_TOKEN_EXPIRE_DAYS)

    # Kiểm tra token đã tồn tại chưa để tránh UNIQUE constraint
    existing = db.query(RefreshTokenDB).filter(
        RefreshTokenDB.token_hash == token_hash
    ).first()

    if existing:
        existing.is_revoked = False
        existing.expires_at = expire.replace(tzinfo=None)
    else:
        db_token = RefreshTokenDB(
            user_id=user_id,
            token_hash=token_hash,
            expires_at=expire.replace(tzinfo=None)
        )
        db.add(db_token)
    db.commit()


def revoke_refresh_token(db: Session, refresh_token: str) -> bool:
    """
    Revoke một refresh token khi logout.
    Returns True nếu thành công, False nếu không tìm thấy.
    """
    token_hash = _hash_token_for_storage(refresh_token)
    db_token = db.query(RefreshTokenDB).filter(
        RefreshTokenDB.token_hash == token_hash,
        RefreshTokenDB.is_revoked == False
    ).first()

    if not db_token:
        return False

    db_token.is_revoked = True
    db.commit()
    return True


def is_refresh_token_valid(db: Session, refresh_token: str) -> bool:
    """Kiểm tra refresh token còn hiệu lực và chưa bị revoke"""
    token_hash = _hash_token_for_storage(refresh_token)
    db_token = db.query(RefreshTokenDB).filter(
        RefreshTokenDB.token_hash == token_hash,
        RefreshTokenDB.is_revoked == False
    ).first()

    if not db_token:
        return False

    # Kiểm tra hết hạn
    if db_token.expires_at < datetime.now(timezone.utc).replace(tzinfo=None):
        return False

    return True


# ─── FastAPI Dependencies ─────────────────────────────────────

def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db)
) -> UserDB:
    """
    Dependency: Xác thực Bearer token, trả về user hiện tại.
    Sử dụng: current_user: UserDB = Depends(get_current_user)
    """
    token = credentials.credentials
    token_data = decode_token(token)

    if token_data.token_type != "access":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Cần sử dụng access token"
        )

    user = db.query(UserDB).filter(UserDB.id == token_data.user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Người dùng không tồn tại"
        )
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Tài khoản đã bị vô hiệu hóa"
        )
    return user


def get_admin_user(current_user: UserDB = Depends(get_current_user)) -> UserDB:
    """
    Dependency: Chỉ cho phép admin.
    Sử dụng: admin: UserDB = Depends(get_admin_user)
    """
    if current_user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Quyền truy cập bị từ chối. Chỉ admin mới có quyền này."
        )
    return current_user
