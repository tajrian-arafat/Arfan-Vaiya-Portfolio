from datetime import UTC, datetime
from typing import Any

from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.models import (
    ContactInquiry,
    ContactSettings,
    ContentStatus,
    CtaSettings,
    FooterSettings,
    GalleryItem,
    Location,
    MediaAsset,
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
    Experience,
    Testimonial,
    ThemeSettings,
    Video,
)

settings = get_settings()


def media_url(asset: MediaAsset | None) -> str | None:
    if asset is None:
        return None
    return f"{settings.media_url_prefix}/{asset.filename}"


def media_dict(db: Session, asset_id: int | None) -> dict[str, Any] | None:
    if asset_id is None:
        return None
    asset = db.get(MediaAsset, asset_id)
    if asset is None:
        return None
    return {
        "id": asset.id,
        "url": media_url(asset),
        "alt_text": asset.alt_text,
        "original_name": asset.original_name,
        "mime_type": asset.mime_type,
    }


def published_filter(include_drafts: bool) -> set[str]:
    if include_drafts:
        return {ContentStatus.DRAFT.value, ContentStatus.PUBLISHED.value}
    return {ContentStatus.PUBLISHED.value}


def list_entities(db: Session, model: Any, include_drafts: bool) -> list[Any]:
    allowed = published_filter(include_drafts)
    return (
        db.query(model)
        .filter(model.status.in_(allowed))
        .order_by(model.sort_order.asc(), model.id.asc())
        .all()
    )


def visible_sections(db: Session, include_drafts: bool) -> list[Section]:
    allowed = published_filter(include_drafts)
    return (
        db.query(Section)
        .filter(Section.visible.is_(True), Section.status.in_(allowed))
        .order_by(Section.sort_order.asc())
        .all()
    )


def build_public_page(db: Session, include_drafts: bool = False) -> dict[str, Any]:
    site = db.query(SiteSettings).first()
    profile = db.query(Profile).first()
    theme = db.query(ThemeSettings).first()
    contact = db.query(ContactSettings).first()
    cta = db.query(CtaSettings).first()
    footer = db.query(FooterSettings).first()
    seo = db.query(SeoSettings).first()

    return {
        "demo_content_active": site.demo_content_active if site else False,
        "site": {
            "site_name": site.site_name if site else "Portfolio",
            "tagline": site.tagline if site else None,
            "logo": media_dict(db, site.logo_media_id if site else None),
            "favicon": media_dict(db, site.favicon_media_id if site else None),
        },
        "theme": {
            "primary_color": theme.primary_color if theme else "#0B2F69",
            "accent_color": theme.accent_color if theme else "#C9A227",
            "background_color": theme.background_color if theme else "#FAF8F5",
            "heading_font": theme.heading_font if theme else "Fraunces",
            "body_font": theme.body_font if theme else "DM Sans",
        },
        "profile": {
            "display_name": profile.display_name if profile else "",
            "professional_title": profile.professional_title if profile else "",
            "headline": profile.headline if profile else None,
            "tagline": profile.tagline if profile else None,
            "short_bio": profile.short_bio if profile else None,
            "long_bio": profile.long_bio if profile else None,
            "specializations": profile.specializations if profile else [],
            "hero_badge_text": profile.hero_badge_text if profile else None,
            "hero_secondary_badge": profile.hero_secondary_badge if profile else None,
            "registration_number": profile.registration_number if profile else None,
            "profile_photo": media_dict(db, profile.profile_photo_id if profile else None),
            "hero_image": media_dict(db, profile.hero_image_id if profile else None),
            "cv": media_dict(db, profile.cv_media_id if profile else None),
        },
        "sections": [
            {"key": s.key, "title": s.title, "subtitle": s.subtitle, "sort_order": s.sort_order}
            for s in visible_sections(db, include_drafts)
        ],
        "statistics": [
            {"id": s.id, "label": s.label, "value": s.value, "icon": s.icon, "sort_order": s.sort_order}
            for s in list_entities(db, Statistic, include_drafts)
        ],
        "services": [
            {
                "id": s.id,
                "title": s.title,
                "subtitle": s.subtitle,
                "description": s.description,
                "featured": s.featured,
                "image": media_dict(db, s.image_id),
                "sort_order": s.sort_order,
            }
            for s in list_entities(db, Service, include_drafts)
        ],
        "qualifications": [
            {
                "id": q.id,
                "title": q.title,
                "institution": q.institution,
                "year": q.year,
                "description": q.description,
                "icon": q.icon,
                "sort_order": q.sort_order,
            }
            for q in list_entities(db, Qualification, include_drafts)
        ],
        "experience": [
            {
                "id": e.id,
                "role": e.role,
                "organization": e.organization,
                "period": e.period,
                "description": e.description,
                "current": e.current,
                "sort_order": e.sort_order,
            }
            for e in list_entities(db, Experience, include_drafts)
        ],
        "testimonials": [
            {
                "id": t.id,
                "quote": t.quote,
                "author_name": t.author_name,
                "author_role": t.author_role,
                "rating": t.rating,
                "photo": media_dict(db, t.photo_id),
                "featured": t.featured,
                "sort_order": t.sort_order,
            }
            for t in list_entities(db, Testimonial, include_drafts)
        ],
        "videos": [
            {
                "id": v.id,
                "title": v.title,
                "platform": v.platform,
                "embed_url": v.embed_url,
                "thumbnail": media_dict(db, v.thumbnail_id),
                "sort_order": v.sort_order,
            }
            for v in list_entities(db, Video, include_drafts)
        ],
        "organizations": [
            {
                "id": o.id,
                "name": o.name,
                "role": o.role,
                "url": o.url,
                "logo": media_dict(db, o.logo_id),
                "sort_order": o.sort_order,
            }
            for o in list_entities(db, Organization, include_drafts)
        ],
        "team_image": media_dict(
            db,
            next(
                (o.logo_id for o in list_entities(db, Organization, include_drafts) if o.logo_id),
                None,
            ),
        ),
        "gallery": [
            {
                "id": g.id,
                "caption": g.caption,
                "image": media_dict(db, g.image_id),
                "sort_order": g.sort_order,
            }
            for g in list_entities(db, GalleryItem, include_drafts)
        ],
        "social_links": [
            {
                "id": s.id,
                "platform": s.platform,
                "label": s.label,
                "url": s.url,
                "enabled": s.enabled,
                "sort_order": s.sort_order,
            }
            for s in list_entities(db, SocialLink, include_drafts)
            if s.enabled
        ],
        "locations": [
            {
                "id": l.id,
                "name": l.name,
                "address": l.address,
                "map_embed_url": l.map_embed_url,
                "map_url": l.map_url,
                "consultation_days": l.consultation_days,
                "hours": l.hours,
                "phone": l.phone,
                "is_primary": l.is_primary,
                "sort_order": l.sort_order,
            }
            for l in list_entities(db, Location, include_drafts)
        ],
        "contact": {
            "phone": contact.phone if contact else None,
            "email": contact.email if contact else None,
            "whatsapp": contact.whatsapp if contact else None,
            "review_url": contact.review_url if contact else None,
            "form_enabled": contact.form_enabled if contact else True,
            "form_success_message": contact.form_success_message if contact else "Thank you.",
        },
        "cta": {
            "headline": cta.headline if cta else "",
            "description": cta.description if cta else None,
            "primary_label": cta.primary_label if cta else "Get in Touch",
            "primary_action": cta.primary_action if cta else "contact",
            "primary_value": cta.primary_value if cta else None,
            "trust_badges": cta.trust_badges if cta else [],
        },
        "navigation": [
            {"id": n.id, "label": n.label, "target": n.target, "sort_order": n.sort_order}
            for n in list_entities(db, NavigationItem, include_drafts)
            if n.visible
        ],
        "footer": {
            "about_text": footer.about_text if footer else None,
            "copyright_text": footer.copyright_text if footer else None,
            "columns": footer.columns if footer else [],
        },
        "seo": {
            "page_title": seo.page_title if seo else "Portfolio",
            "meta_description": seo.meta_description if seo else "",
            "keywords": seo.keywords if seo else None,
            "canonical_url": seo.canonical_url if seo else None,
            "og_title": seo.og_title if seo else None,
            "og_description": seo.og_description if seo else None,
            "og_image": media_dict(db, seo.og_image_id if seo else None),
            "schema_type": seo.schema_type if seo else "Person",
            "structured_data": seo.structured_data if seo else {},
        },
    }


def publish_all(db: Session, user_id: int) -> int:
    publishable_models = [
        Profile,
        Section,
        Statistic,
        Service,
        Qualification,
        Experience,
        Testimonial,
        Video,
        Organization,
        GalleryItem,
        SocialLink,
        Location,
        ContactSettings,
        CtaSettings,
        NavigationItem,
        FooterSettings,
        SeoSettings,
    ]
    count = 0
    now = datetime.now(UTC)
    for model in publishable_models:
        rows = db.query(model).filter(model.status == ContentStatus.DRAFT.value).all()
        for row in rows:
            row.status = ContentStatus.PUBLISHED.value
            row.published_at = now
            count += 1
    db.commit()
    from app.services.auth_service import log_action

    log_action(db, user_id, "publish_all", "site", None)
    return count


def dashboard_stats(db: Session) -> dict[str, Any]:
    def count(model: Any, status: str | None = None) -> int:
        q = db.query(model)
        if status:
            q = q.filter(model.status == status)
        return q.count()

    return {
        "profile_complete": bool(db.query(Profile).first()),
        "published_services": count(Service, ContentStatus.PUBLISHED.value),
        "draft_services": count(Service, ContentStatus.DRAFT.value),
        "published_testimonials": count(Testimonial, ContentStatus.PUBLISHED.value),
        "media_count": db.query(MediaAsset).count(),
        "inquiries_new": db.query(ContactInquiry).filter_by(status="new").count(),
        "sections_visible": db.query(Section).filter(Section.visible.is_(True)).count(),
        "demo_content_active": db.query(SiteSettings).first().demo_content_active if db.query(SiteSettings).first() else False,
    }
