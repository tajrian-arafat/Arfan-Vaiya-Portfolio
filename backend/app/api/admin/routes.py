from typing import Any, Callable, Type

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile, status
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_user, require_roles
from app.core.security import create_preview_token
from app.models import (
    AdminUser,
    ContactSettings,
    CtaSettings,
    Experience,
    FooterSettings,
    GalleryItem,
    Location,
    NavigationItem,
    Organization,
    Profile,
    Qualification,
    Section,
    SeoSettings,
    Service,
    SiteSettings,
    SocialLink,
    Statistic,
    Testimonial,
    ThemeSettings,
    UserRole,
    Video,
    MediaAsset,
    ContactInquiry,
)
from app.schemas.auth import AdminUserOut, LoginRequest, RefreshRequest, TokenResponse
from app.schemas.common import ApiResponse
from app.schemas.content import (
    ContactSettingsUpdate,
    CtaSettingsUpdate,
    ExperienceCreate,
    ExperienceUpdate,
    FooterSettingsUpdate,
    GalleryItemCreate,
    GalleryItemUpdate,
    LocationCreate,
    LocationUpdate,
    NavigationItemCreate,
    NavigationItemUpdate,
    OrganizationCreate,
    OrganizationUpdate,
    ProfileUpdate,
    QualificationCreate,
    QualificationUpdate,
    ReorderRequest,
    SectionUpdate,
    SeoSettingsUpdate,
    ServiceCreate,
    ServiceUpdate,
    SiteSettingsUpdate,
    SocialLinkCreate,
    SocialLinkUpdate,
    StatisticCreate,
    StatisticUpdate,
    TestimonialCreate,
    TestimonialUpdate,
    ThemeSettingsUpdate,
    VideoCreate,
    VideoUpdate,
)
from app.core.serialize import row_to_dict
from app.services.auth_service import authenticate_user, issue_tokens, log_action, refresh_access_token, save_upload
from app.services.content_service import build_public_page, dashboard_stats, media_dict, publish_all

router = APIRouter(prefix="/admin", tags=["admin"])


@router.post("/auth/login", response_model=ApiResponse[TokenResponse])
def login(payload: LoginRequest, db: Session = Depends(get_db)) -> ApiResponse[TokenResponse]:
    user = authenticate_user(db, payload.email, payload.password)
    tokens = issue_tokens(db, user)
    return ApiResponse(data=TokenResponse(**tokens))


@router.post("/auth/refresh", response_model=ApiResponse[dict])
def refresh(payload: RefreshRequest, db: Session = Depends(get_db)) -> ApiResponse[dict]:
    return ApiResponse(data=refresh_access_token(db, payload.refresh_token))


@router.get("/auth/me", response_model=ApiResponse[AdminUserOut])
def me(user: AdminUser = Depends(get_current_user)) -> ApiResponse[AdminUserOut]:
    return ApiResponse(data=AdminUserOut(id=user.id, email=user.email, full_name=user.full_name, role=user.role))


@router.get("/dashboard", response_model=ApiResponse[dict])
def dashboard(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    return ApiResponse(data=dashboard_stats(db))


@router.get("/preview-token", response_model=ApiResponse[dict])
def preview_token(user: AdminUser = Depends(get_current_user)) -> ApiResponse[dict]:
    return ApiResponse(data={"preview_token": create_preview_token()})


@router.post("/publish", response_model=ApiResponse[dict])
def publish(user: AdminUser = Depends(require_roles(UserRole.ADMIN, UserRole.SUPER_ADMIN)), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    count = publish_all(db, user.id)
    return ApiResponse(data={"published_count": count})


@router.get("/page", response_model=ApiResponse[dict])
def admin_page(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    return ApiResponse(data=build_public_page(db, include_drafts=True))


def _update_singleton(db: Session, model: Type[Any], payload: BaseModel) -> Any:
    row = db.query(model).first()
    if row is None:
        row = model()
        db.add(row)
    for key, value in payload.model_dump(exclude_unset=True).items():
        setattr(row, key, value)
    db.commit()
    db.refresh(row)
    return row


@router.get("/profile", response_model=ApiResponse[dict])
def get_profile(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    profile = db.query(Profile).first()
    return ApiResponse(data={"profile": row_to_dict(profile) if profile else None})


@router.put("/profile", response_model=ApiResponse[dict])
def update_profile(payload: ProfileUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, Profile, payload)
    if not row.display_name:
        row.display_name = "Placeholder Name"
    log_action(db, user.id, "update_profile", "profile", row.id)
    return ApiResponse(data={"profile": row_to_dict(row)})


@router.get("/site-settings", response_model=ApiResponse[dict])
def get_site_settings(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    site = db.query(SiteSettings).first()
    return ApiResponse(data={"site": row_to_dict(site) if site else None})


@router.put("/site-settings", response_model=ApiResponse[dict])
def update_site_settings(payload: SiteSettingsUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, SiteSettings, payload)
    return ApiResponse(data={"site": row_to_dict(row)})


@router.put("/theme", response_model=ApiResponse[dict])
def update_theme(payload: ThemeSettingsUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, ThemeSettings, payload)
    return ApiResponse(data={"theme": row_to_dict(row)})


@router.put("/contact-settings", response_model=ApiResponse[dict])
def update_contact_settings(payload: ContactSettingsUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, ContactSettings, payload)
    return ApiResponse(data={"contact": row_to_dict(row)})


@router.put("/cta-settings", response_model=ApiResponse[dict])
def update_cta_settings(payload: CtaSettingsUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, CtaSettings, payload)
    return ApiResponse(data={"cta": row_to_dict(row)})


@router.put("/seo-settings", response_model=ApiResponse[dict])
def update_seo_settings(payload: SeoSettingsUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, SeoSettings, payload)
    return ApiResponse(data={"seo": row_to_dict(row)})


@router.put("/footer-settings", response_model=ApiResponse[dict])
def update_footer_settings(payload: FooterSettingsUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = _update_singleton(db, FooterSettings, payload)
    return ApiResponse(data={"footer": row_to_dict(row)})


def _crud_routes(model: Type[Any], create_schema: Type[BaseModel], update_schema: Type[BaseModel], path: str) -> None:
    @router.get(f"/{path}", response_model=ApiResponse[list])
    def list_items(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[list]:
        rows = db.query(model).order_by(model.sort_order.asc()).all()
        return ApiResponse(data=[row_to_dict(r) for r in rows])

    @router.post(f"/{path}", response_model=ApiResponse[dict], status_code=status.HTTP_201_CREATED)
    def create_item(payload: create_schema, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
        row = model(**payload.model_dump())
        db.add(row)
        db.commit()
        db.refresh(row)
        log_action(db, user.id, f"create_{path}", path, row.id)
        return ApiResponse(data=row_to_dict(row))

    @router.put(f"/{path}/{{item_id}}", response_model=ApiResponse[dict])
    def update_item(item_id: int, payload: update_schema, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
        row = db.get(model, item_id)
        if row is None:
            raise HTTPException(status_code=404, detail="Not found")
        for key, value in payload.model_dump(exclude_unset=True).items():
            setattr(row, key, value)
        db.commit()
        db.refresh(row)
        return ApiResponse(data=row_to_dict(row))

    @router.delete(f"/{path}/{{item_id}}", response_model=ApiResponse[dict])
    def delete_item(item_id: int, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
        row = db.get(model, item_id)
        if row is None:
            raise HTTPException(status_code=404, detail="Not found")
        db.delete(row)
        db.commit()
        return ApiResponse(data={"deleted": True, "id": item_id})


for args in [
    (Statistic, StatisticCreate, StatisticUpdate, "statistics"),
    (Service, ServiceCreate, ServiceUpdate, "services"),
    (Qualification, QualificationCreate, QualificationUpdate, "qualifications"),
    (Experience, ExperienceCreate, ExperienceUpdate, "experience"),
    (Testimonial, TestimonialCreate, TestimonialUpdate, "testimonials"),
    (Video, VideoCreate, VideoUpdate, "videos"),
    (SocialLink, SocialLinkCreate, SocialLinkUpdate, "social-links"),
    (Location, LocationCreate, LocationUpdate, "locations"),
    (NavigationItem, NavigationItemCreate, NavigationItemUpdate, "navigation"),
    (GalleryItem, GalleryItemCreate, GalleryItemUpdate, "gallery"),
    (Organization, OrganizationCreate, OrganizationUpdate, "organizations"),
]:
    _crud_routes(*args)


@router.get("/sections", response_model=ApiResponse[list])
def list_sections(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[list]:
    rows = db.query(Section).order_by(Section.sort_order.asc()).all()
    return ApiResponse(data=[row_to_dict(r) for r in rows])


@router.put("/sections/{item_id}", response_model=ApiResponse[dict])
def update_section(item_id: int, payload: SectionUpdate, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = db.get(Section, item_id)
    if row is None:
        raise HTTPException(status_code=404, detail="Not found")
    for key, value in payload.model_dump(exclude_unset=True).items():
        setattr(row, key, value)
    db.commit()
    db.refresh(row)
    return ApiResponse(data=row_to_dict(row))


@router.put("/sections/reorder", response_model=ApiResponse[dict])
def reorder_sections(payload: ReorderRequest, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    for item in payload.items:
        row = db.get(Section, item.id)
        if row:
            row.sort_order = item.sort_order
    db.commit()
    return ApiResponse(data={"reordered": len(payload.items)})


@router.get("/inquiries", response_model=ApiResponse[list])
def list_inquiries(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[list]:
    rows = db.query(ContactInquiry).order_by(ContactInquiry.created_at.desc()).all()
    return ApiResponse(data=[row_to_dict(r) for r in rows])


@router.post("/media/upload", response_model=ApiResponse[dict])
async def upload_media(
    file: UploadFile = File(...),
    alt_text: str | None = None,
    user: AdminUser = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ApiResponse[dict]:
    asset = await save_upload(db, file, alt_text, user.id)
    return ApiResponse(data={**row_to_dict(asset), "url": media_dict(db, asset.id)})


@router.delete("/media/{item_id}", response_model=ApiResponse[dict])
def delete_media(item_id: int, user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[dict]:
    row = db.get(MediaAsset, item_id)
    if row is None:
        raise HTTPException(status_code=404, detail="Not found")
    from pathlib import Path
    from app.core.config import get_settings

    path = Path(get_settings().media_root) / row.filename
    if path.exists():
        path.unlink()
    db.delete(row)
    db.commit()
    log_action(db, user.id, "delete_media", "media", item_id)
    return ApiResponse(data={"deleted": True, "id": item_id})


@router.get("/media", response_model=ApiResponse[list])
def list_media(user: AdminUser = Depends(get_current_user), db: Session = Depends(get_db)) -> ApiResponse[list]:
    rows = db.query(MediaAsset).order_by(MediaAsset.created_at.desc()).all()
    return ApiResponse(data=[{**row_to_dict(r), "url": media_dict(db, r.id)} for r in rows])
