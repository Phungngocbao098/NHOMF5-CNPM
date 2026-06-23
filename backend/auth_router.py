"""
SCRUM-73: API Đăng ký tài khoản  → POST /api/auth/register
SCRUM-74: API Đăng nhập          → POST /api/auth/login
SCRUM-75: JWT Authentication     → POST /api/auth/refresh, POST /api/auth/logout
                                   GET  /api/auth/me
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from datetime import datetime

from database import get_db, UserDB
from models import (
    RegisterRequest, RegisterResponse,
    LoginRequest, LoginResponse, UserPublic,
    RefreshTokenRequest, RefreshTokenResponse,
    LogoutRequest, MessageResponse
)
from auth import (
    hash_password, verify_password,
    create_access_token, create_refresh_token,
    decode_token, store_refresh_token,
    revoke_refresh_token, is_refresh_token_valid,
    get_current_user,
    ACCESS_TOKEN_EXPIRE_MINUTES, REFRESH_TOKEN_EXPIRE_DAYS
)

router = APIRouter(prefix="/api/auth", tags=["Authentication"])


# ─────────────────────────────────────────────────────────────
# SCRUM-73: POST /api/auth/register — Đăng ký tài khoản
# ─────────────────────────────────────────────────────────────

@router.post(
    "/register",
    response_model=RegisterResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Đăng ký tài khoản mới",
    description="Tạo tài khoản người dùng mới. Username và email phải là duy nhất."
)
def register(request: RegisterRequest, db: Session = Depends(get_db)):
    # 1. Kiểm tra username đã tồn tại chưa
    existing_user = db.query(UserDB).filter(UserDB.username == request.username).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Username '{request.username}' đã được sử dụng"
        )

    # 2. Kiểm tra email đã tồn tại chưa
    existing_email = db.query(UserDB).filter(UserDB.email == request.email).first()
    if existing_email:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Email '{request.email}' đã được đăng ký"
        )

    # 3. Hash mật khẩu và tạo user mới
    hashed_pw = hash_password(request.password)
    new_user = UserDB(
        username=request.username,
        email=request.email,
        hashed_password=hashed_pw,
        full_name=request.full_name,
        phone=request.phone,
        role="user",
        is_active=True,
        created_at=datetime.utcnow()
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return RegisterResponse(
        message="Đăng ký tài khoản thành công!",
        user_id=new_user.id,
        username=new_user.username,
        email=new_user.email,
        created_at=new_user.created_at
    )


# ─────────────────────────────────────────────────────────────
# SCRUM-74: POST /api/auth/login — Đăng nhập
# ─────────────────────────────────────────────────────────────

@router.post(
    "/login",
    response_model=LoginResponse,
    summary="Đăng nhập",
    description="Đăng nhập bằng username (hoặc email) và mật khẩu. Trả về JWT access token và refresh token."
)
def login(request: LoginRequest, db: Session = Depends(get_db)):
    # 1. Tìm user theo username HOẶC email
    user = db.query(UserDB).filter(
        (UserDB.username == request.username.lower()) |
        (UserDB.email == request.username.lower())
    ).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Tên đăng nhập hoặc mật khẩu không đúng"
        )

    # 2. Kiểm tra mật khẩu
    if not verify_password(request.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Tên đăng nhập hoặc mật khẩu không đúng"
        )

    # 3. Kiểm tra tài khoản có bị khóa không
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Tài khoản đã bị vô hiệu hóa. Vui lòng liên hệ admin."
        )

    # 4. Tạo JWT tokens (SCRUM-75)
    access_token = create_access_token(user.id, user.username, user.role)
    refresh_token = create_refresh_token(user.id, user.username, user.role)

    # 5. Lưu refresh token vào DB để hỗ trợ logout/revoke
    store_refresh_token(db, user.id, refresh_token)

    return LoginResponse(
        message="Đăng nhập thành công!",
        access_token=access_token,
        refresh_token=refresh_token,
        token_type="bearer",
        expires_in=ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        user=UserPublic.model_validate(user)
    )


# ─────────────────────────────────────────────────────────────
# SCRUM-75: POST /api/auth/refresh — Làm mới Access Token
# ─────────────────────────────────────────────────────────────

@router.post(
    "/refresh",
    response_model=RefreshTokenResponse,
    summary="Làm mới Access Token",
    description="Dùng refresh token để lấy access token mới khi access token hết hạn."
)
def refresh_token(request: RefreshTokenRequest, db: Session = Depends(get_db)):
    # 1. Decode và verify refresh token
    try:
        token_data = decode_token(request.refresh_token)
    except HTTPException:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Refresh token không hợp lệ hoặc đã hết hạn"
        )

    if token_data.token_type != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token không phải là refresh token"
        )

    # 2. Kiểm tra refresh token trong DB (chưa bị revoke)
    if not is_refresh_token_valid(db, request.refresh_token):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Refresh token đã bị thu hồi hoặc không tồn tại"
        )

    # 3. Kiểm tra user vẫn còn active
    user = db.query(UserDB).filter(UserDB.id == token_data.user_id).first()
    if not user or not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Người dùng không tồn tại hoặc đã bị vô hiệu hóa"
        )

    # 4. Cấp access token mới
    new_access_token = create_access_token(user.id, user.username, user.role)

    return RefreshTokenResponse(
        access_token=new_access_token,
        token_type="bearer",
        expires_in=ACCESS_TOKEN_EXPIRE_MINUTES * 60
    )


# ─────────────────────────────────────────────────────────────
# SCRUM-75: POST /api/auth/logout — Đăng xuất
# ─────────────────────────────────────────────────────────────

@router.post(
    "/logout",
    response_model=MessageResponse,
    summary="Đăng xuất",
    description="Thu hồi refresh token, buộc đăng nhập lại lần sau."
)
def logout(request: LogoutRequest, db: Session = Depends(get_db)):
    success = revoke_refresh_token(db, request.refresh_token)

    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Refresh token không tìm thấy hoặc đã bị thu hồi"
        )

    return MessageResponse(message="Đăng xuất thành công!", success=True)


# ─────────────────────────────────────────────────────────────
# SCRUM-75: GET /api/auth/me — Lấy thông tin user hiện tại
# ─────────────────────────────────────────────────────────────

@router.get(
    "/me",
    response_model=UserPublic,
    summary="Lấy thông tin người dùng hiện tại",
    description="Yêu cầu Bearer access token hợp lệ trong header Authorization."
)
def get_me(current_user: UserDB = Depends(get_current_user)):
    return UserPublic.model_validate(current_user)
