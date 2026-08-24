"""Copy bundled demo images into media storage and create MediaAsset rows."""

from __future__ import annotations

import shutil
import uuid
from pathlib import Path

from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.models import MediaAsset

DEMO_ASSETS_DIR = Path(__file__).resolve().parent / "demo_assets"


def _copy_demo_file(source_name: str, alt_text: str) -> tuple[str, int]:
    settings = get_settings()
    media_root = Path(settings.media_root)
    media_root.mkdir(parents=True, exist_ok=True)

    source = DEMO_ASSETS_DIR / source_name
    if not source.exists():
        raise FileNotFoundError(f"Demo asset missing: {source}")

    ext = source.suffix.lower()
    filename = f"demo-{uuid.uuid4().hex[:12]}{ext}"
    dest = media_root / filename
    shutil.copy2(source, dest)
    return filename, dest.stat().st_size


def create_demo_asset(
    db: Session,
    source_name: str,
    alt_text: str,
    original_name: str | None = None,
) -> MediaAsset:
    filename, size_bytes = _copy_demo_file(source_name, alt_text)
    asset = MediaAsset(
        filename=filename,
        original_name=original_name or source_name,
        mime_type="image/jpeg",
        size_bytes=size_bytes,
        alt_text=alt_text,
    )
    db.add(asset)
    db.flush()
    return asset


# Named copies shown in Admin → Media Library. Kept separate from the
# generic demo filenames so editors can pick the doctor portraits easily.
PORTRAIT_LIBRARY_ASSETS: tuple[tuple[str, str, str], ...] = (
    ("hero.jpg", "Dr-Raihan-hero-portrait.jpg", "Dr. Arfanullah Raihan, lead consultant ophthalmologist"),
    ("profile.jpg", "Dr-Raihan-about-portrait.jpg", "Dr. Arfanullah Raihan in the consultation chamber"),
    ("service-exam.jpg", "Dr-Raihan-slitlamp-exam.jpg", "Slit-lamp examination with a young patient"),
    ("service-surgery.jpg", "Dr-Raihan-operating-theatre.jpg", "Dr. Arfanullah Raihan in the ophthalmic operating theatre"),
    ("team-rounds.jpg", "Dr-Raihan-clinical-rounds.jpg", "Hospital clinical rounds with the ophthalmology team"),
    ("gallery1.jpg", "clinic-reception.jpg", "Modern ophthalmology clinic reception"),
    ("gallery2.jpg", "clinic-consultation-suite.jpg", "Private eye examination room"),
    ("gallery3.jpg", "clinic-diagnostics.jpg", "Ophthalmic diagnostic equipment"),
    ("gallery4.jpg", "Dr-Raihan-in-clinic.jpg", "Dr. Arfanullah Raihan at the examination desk"),
)


def ensure_portrait_library(db: Session) -> list[MediaAsset]:
    """Add doctor portraits and clinic photos even when the library already has items."""
    if not DEMO_ASSETS_DIR.exists():
        return []

    created: list[MediaAsset] = []
    for source_name, original_name, alt_text in PORTRAIT_LIBRARY_ASSETS:
        existing = db.query(MediaAsset).filter(MediaAsset.original_name == original_name).first()
        if existing is not None:
            continue
        created.append(create_demo_asset(db, source_name, alt_text, original_name=original_name))
    if created:
        db.commit()
    return created


def _named_asset(db: Session, original_name: str) -> MediaAsset | None:
    return db.query(MediaAsset).filter(MediaAsset.original_name == original_name).order_by(MediaAsset.id.desc()).first()


def upsert_named_asset(db: Session, source_name: str, original_name: str, alt_text: str) -> MediaAsset | None:
    source = DEMO_ASSETS_DIR / source_name
    if not source.exists():
        return _named_asset(db, original_name)

    existing = _named_asset(db, original_name)
    if existing is None:
        return create_demo_asset(db, source_name, alt_text, original_name=original_name)

    settings = get_settings()
    dest = Path(settings.media_root) / existing.filename
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source, dest)
    existing.size_bytes = dest.stat().st_size
    existing.alt_text = alt_text
    existing.mime_type = "image/jpeg"
    return existing


def ensure_section_photos(db: Session) -> None:
    """Place hero, about, services, surgery, and team photos on the live page."""
    from datetime import UTC, datetime

    from app.models import ContentStatus, GalleryItem, Organization, Profile, Section, Service

    ensure_portrait_library(db)

    hero = upsert_named_asset(
        db,
        "hero.jpg",
        "Dr-Raihan-hero-portrait.jpg",
        "Dr. Arfanullah Raihan, lead consultant ophthalmologist",
    )
    about = upsert_named_asset(
        db,
        "profile.jpg",
        "Dr-Raihan-about-portrait.jpg",
        "Dr. Arfanullah Raihan in the consultation chamber",
    )
    exam = upsert_named_asset(
        db,
        "service-exam.jpg",
        "Dr-Raihan-slitlamp-exam.jpg",
        "Slit-lamp examination with a young patient",
    )
    surgery = upsert_named_asset(
        db,
        "service-surgery.jpg",
        "Dr-Raihan-operating-theatre.jpg",
        "Dr. Arfanullah Raihan in the ophthalmic operating theatre",
    )
    team = upsert_named_asset(
        db,
        "team-rounds.jpg",
        "Dr-Raihan-clinical-rounds.jpg",
        "Hospital clinical rounds with the ophthalmology team",
    )

    profile = db.query(Profile).first()
    if profile:
        if hero is not None:
            profile.hero_image_id = hero.id
        if about is not None:
            profile.profile_photo_id = about.id

    services = db.query(Service).order_by(Service.sort_order, Service.id).all()
    if services and exam is not None:
        services[0].image_id = exam.id
        services[0].title = "Comprehensive Eye Exam"
        services[0].subtitle = "Clinical Procedures"
        services[0].featured = True
        services[0].description = (
            "Hands-on slit-lamp examination and complete vision assessment for every age, "
            "including pediatric eye care."
        )
    if len(services) >= 2 and surgery is not None:
        services[1].image_id = surgery.id
        services[1].title = "Cataract & Advanced Eye Surgery"
        services[1].subtitle = "Surgical Care"
        services[1].description = (
            "Cataract surgery and advanced ophthalmic procedures in a modern operating theatre, "
            "with careful planning and post-operative follow-up."
        )

    titles = {
        "about": ("Biography & Qualifications", "Doctor's chamber and academic profile"),
        "services": ("Clinical Procedures", "Hands-on diagnostic and surgical eye care"),
        "organizations": ("Hospital Affiliations & Clinical Practice", "Collaborative hospital rounds and professional network"),
    }
    for key, (title, subtitle) in titles.items():
        section = db.query(Section).filter(Section.key == key).first()
        if section:
            section.title = title
            section.subtitle = subtitle

    org = db.query(Organization).order_by(Organization.sort_order, Organization.id).first()
    if org is not None and team is not None:
        org.logo_id = team.id

    if team is not None:
        existing = db.query(GalleryItem).filter(GalleryItem.caption == "Hospital clinical rounds").first()
        if existing is None:
            next_order = db.query(GalleryItem).count()
            db.add(
                GalleryItem(
                    caption="Hospital clinical rounds",
                    image_id=team.id,
                    sort_order=next_order,
                    status=ContentStatus.PUBLISHED.value,
                    published_at=datetime.now(UTC),
                )
            )

    db.commit()


def ensure_demo_media(db: Session) -> None:
    """Attach demo images when media library is empty (including existing seeded DBs)."""
    if db.query(MediaAsset).count() > 0:
        return

    if not DEMO_ASSETS_DIR.exists():
        return

    assets = {
        "profile": create_demo_asset(db, "profile.jpg", "Dr. Arfanullah Raihan — ophthalmologist portrait"),
        "hero": create_demo_asset(db, "hero.jpg", "Eye care clinic — ophthalmology"),
        "service1": create_demo_asset(db, "service1.jpg", "Professional consultation"),
        "service2": create_demo_asset(db, "service2.jpg", "Specialized assessment"),
        "service3": create_demo_asset(db, "service3.jpg", "Preventive care program"),
        "testimonial1": create_demo_asset(db, "testimonial1.jpg", "Client A portrait"),
        "testimonial2": create_demo_asset(db, "testimonial2.jpg", "Client B portrait"),
        "gallery1": create_demo_asset(db, "gallery1.jpg", "Modern ophthalmology clinic reception"),
        "gallery2": create_demo_asset(db, "gallery2.jpg", "Private eye examination room"),
        "gallery3": create_demo_asset(db, "gallery3.jpg", "Ophthalmic diagnostic equipment"),
        "gallery4": create_demo_asset(db, "gallery4.jpg", "Dr. Arfanullah Raihan in clinic"),
        "og": create_demo_asset(db, "hero.jpg", "Dr. Arfanullah Raihan — consultant ophthalmologist"),
    }

    from app.models import (
        FooterSettings,
        GalleryItem,
        Organization,
        Profile,
        SeoSettings,
        Service,
        SiteSettings,
        Testimonial,
        Video,
    )

    profile = db.query(Profile).first()
    if profile:
        profile.profile_photo_id = assets["profile"].id
        profile.hero_image_id = assets["hero"].id

    site = db.query(SiteSettings).first()
    if site:
        site.logo_media_id = assets["profile"].id

    seo = db.query(SeoSettings).first()
    if seo:
        seo.og_image_id = assets["og"].id

    services = db.query(Service).order_by(Service.sort_order).all()
    service_images = [assets["service1"], assets["service2"], assets["service3"]]
    for service, image in zip(services, service_images, strict=False):
        service.image_id = image.id

    testimonials = db.query(Testimonial).order_by(Testimonial.sort_order).all()
    testimonial_images = [assets["testimonial1"], assets["testimonial2"]]
    for testimonial, image in zip(testimonials, testimonial_images, strict=False):
        testimonial.photo_id = image.id

    if db.query(GalleryItem).count() == 0:
        captions = [
            "Welcoming reception",
            "Private consultation suite",
            "Diagnostic equipment",
            "In-clinic consultation",
        ]
        for i, (key, caption) in enumerate(zip(["gallery1", "gallery2", "gallery3", "gallery4"], captions, strict=True)):
            from datetime import UTC, datetime

            from app.models import ContentStatus

            db.add(
                GalleryItem(
                    caption=caption,
                    image_id=assets[key].id,
                    sort_order=i,
                    status=ContentStatus.PUBLISHED.value,
                    published_at=datetime.now(UTC),
                )
            )

    if db.query(Organization).count() == 0:
        from app.models import ContentStatus
        from datetime import UTC, datetime

        orgs = [
            ("Example Medical Center", "Senior Consultant", "https://example.com"),
            ("National Health Board", "Board Member", "https://example.com"),
            ("Institute of Excellence", "Fellow", "https://example.com"),
        ]
        for i, (name, role, url) in enumerate(orgs):
            db.add(
                Organization(
                    name=name,
                    role=role,
                    url=url,
                    sort_order=i,
                    status=ContentStatus.PUBLISHED.value,
                    published_at=datetime.now(UTC),
                )
            )

    video = db.query(Video).first()
    if video and video.thumbnail_id is None:
        video.thumbnail_id = assets["hero"].id

    footer = db.query(FooterSettings).first()
    if footer and not footer.columns:
        footer.columns = [
            {
                "title": "Quick Links",
                "links": [
                    {"label": "About", "target": "about"},
                    {"label": "Services", "target": "services"},
                    {"label": "Contact", "target": "contact_form"},
                ],
            },
            {
                "title": "Office Hours",
                "items": [
                    "Mon — Fri: 9:00 AM — 5:00 PM",
                    "Saturday: By appointment",
                    "Sunday: Closed",
                ],
            },
        ]

    db.commit()
