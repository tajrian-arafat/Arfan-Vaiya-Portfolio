import hashlib
import uuid
from datetime import UTC, datetime, timedelta
from pathlib import Path

from fastapi import HTTPException, UploadFile, status
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_token,
    get_password_hash,
    verify_password,
)
from app.models import AdminUser, AuditLog, RefreshToken, UserRole

settings = get_settings()
ALLOWED_MIME = {"image/jpeg", "image/png", "image/webp", "application/pdf"}


def log_action(db: Session, user_id: int | None, action: str, entity_type: str | None = None, entity_id: int | None = None) -> None:
    db.add(AuditLog(user_id=user_id, action=action, entity_type=entity_type, entity_id=entity_id))
    db.commit()


def authenticate_user(db: Session, email: str, password: str) -> AdminUser:
    user = db.query(AdminUser).filter(AdminUser.email == email).first()
    if user is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    if user.locked_until and user.locked_until > datetime.now(UTC):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Account locked. Try again later.")
    if not verify_password(password, user.password_hash):
        user.failed_login_attempts += 1
        if user.failed_login_attempts >= 10:
            user.locked_until = datetime.now(UTC) + timedelta(minutes=30)
        db.commit()
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    user.failed_login_attempts = 0
    user.locked_until = None
    db.commit()
    return user


def issue_tokens(db: Session, user: AdminUser) -> dict[str, str]:
    access = create_access_token(str(user.id), {"role": user.role})
    refresh = create_refresh_token(str(user.id))
    db.add(
        RefreshToken(
            user_id=user.id,
            token_hash=hashlib.sha256(refresh.encode()).hexdigest(),
            expires_at=datetime.now(UTC) + timedelta(days=settings.refresh_token_expire_days),
        )
    )
    db.commit()
    log_action(db, user.id, "login")
    return {"access_token": access, "refresh_token": refresh, "token_type": "bearer"}


def refresh_access_token(db: Session, refresh_token: str) -> dict[str, str]:
    try:
        payload = decode_token(refresh_token)
        if payload.get("type") != "refresh":
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid refresh token")
        user = db.get(AdminUser, int(payload["sub"]))
        if user is None or not user.is_active:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="User not found")
        token_hash = hashlib.sha256(refresh_token.encode()).hexdigest()
        stored = db.query(RefreshToken).filter(RefreshToken.token_hash == token_hash, RefreshToken.revoked.is_(False)).first()
        if stored is None or stored.expires_at < datetime.now(UTC):
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Refresh token expired")
        return {"access_token": create_access_token(str(user.id), {"role": user.role}), "token_type": "bearer"}
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid refresh token") from exc


def ensure_default_admin(db: Session) -> None:
    if db.query(AdminUser).count() > 0:
        return
    db.add(
        AdminUser(
            email="admin@example.com",
            password_hash=get_password_hash("Admin123!"),
            full_name="Platform Admin",
            role=UserRole.SUPER_ADMIN.value,
        )
    )
    db.commit()


async def save_upload(db: Session, file: UploadFile, alt_text: str | None, user_id: int) -> "MediaAsset":
    from app.models import MediaAsset

    if file.content_type not in ALLOWED_MIME:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Unsupported file type")
    content = await file.read()
    max_bytes = settings.max_upload_size_mb * 1024 * 1024
    if len(content) > max_bytes:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="File too large")
    ext = Path(file.filename or "upload.bin").suffix or ".bin"
    filename = f"{uuid.uuid4().hex}{ext}"
    media_dir = Path(settings.media_root)
    media_dir.mkdir(parents=True, exist_ok=True)
    target = media_dir / filename
    target.write_bytes(content)
    asset = MediaAsset(
        filename=filename,
        original_name=file.filename or filename,
        mime_type=file.content_type or "application/octet-stream",
        size_bytes=len(content),
        alt_text=alt_text,
    )
    db.add(asset)
    db.commit()
    db.refresh(asset)
    log_action(db, user_id, "media_upload", "media_assets", asset.id)
    return asset
