from datetime import UTC, datetime
from enum import Enum

from sqlalchemy import JSON, Boolean, DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class ContentStatus(str, Enum):
    DRAFT = "draft"
    PUBLISHED = "published"


class UserRole(str, Enum):
    SUPER_ADMIN = "super_admin"
    ADMIN = "admin"
    EDITOR = "editor"


class TimestampMixin:
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=lambda: datetime.now(UTC))
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(UTC), onupdate=lambda: datetime.now(UTC)
    )


class PublishableMixin:
    status: Mapped[str] = mapped_column(String(20), default=ContentStatus.DRAFT.value)
    sort_order: Mapped[int] = mapped_column(Integer, default=0)
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)


class AdminUser(Base, TimestampMixin):
    __tablename__ = "admin_users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    full_name: Mapped[str] = mapped_column(String(255))
    role: Mapped[str] = mapped_column(String(32), default=UserRole.ADMIN.value)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    failed_login_attempts: Mapped[int] = mapped_column(Integer, default=0)
    locked_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)


class RefreshToken(Base, TimestampMixin):
    __tablename__ = "refresh_tokens"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("admin_users.id", ondelete="CASCADE"))
    token_hash: Mapped[str] = mapped_column(String(255), unique=True)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    revoked: Mapped[bool] = mapped_column(Boolean, default=False)


class SiteSettings(Base, TimestampMixin):
    __tablename__ = "site_settings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    site_name: Mapped[str] = mapped_column(String(255), default="Portfolio")
    tagline: Mapped[str | None] = mapped_column(String(500), nullable=True)
    logo_media_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    favicon_media_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    default_locale: Mapped[str] = mapped_column(String(10), default="en")
    demo_content_active: Mapped[bool] = mapped_column(Boolean, default=True)


class Profile(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "profile"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    display_name: Mapped[str] = mapped_column(String(255))
    professional_title: Mapped[str] = mapped_column(String(255))
    headline: Mapped[str | None] = mapped_column(String(500), nullable=True)
    tagline: Mapped[str | None] = mapped_column(String(500), nullable=True)
    short_bio: Mapped[str | None] = mapped_column(Text, nullable=True)
    long_bio: Mapped[str | None] = mapped_column(Text, nullable=True)
    specializations: Mapped[list[str] | None] = mapped_column(JSON, nullable=True)
    profile_photo_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    hero_image_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    hero_badge_text: Mapped[str | None] = mapped_column(String(255), nullable=True)
    hero_secondary_badge: Mapped[str | None] = mapped_column(String(255), nullable=True)
    registration_number: Mapped[str | None] = mapped_column(String(100), nullable=True)
    cv_media_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)


class ThemeSettings(Base, TimestampMixin):
    __tablename__ = "theme_settings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    primary_color: Mapped[str] = mapped_column(String(20), default="#0B2F69")
    accent_color: Mapped[str] = mapped_column(String(20), default="#C9A227")
    background_color: Mapped[str] = mapped_column(String(20), default="#FAF8F5")
    heading_font: Mapped[str] = mapped_column(String(100), default="Fraunces")
    body_font: Mapped[str] = mapped_column(String(100), default="DM Sans")


class Section(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "sections"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    key: Mapped[str] = mapped_column(String(50), unique=True, index=True)
    title: Mapped[str] = mapped_column(String(255))
    subtitle: Mapped[str | None] = mapped_column(String(500), nullable=True)
    visible: Mapped[bool] = mapped_column(Boolean, default=True)


class Statistic(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "statistics"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    label: Mapped[str] = mapped_column(String(255))
    value: Mapped[str] = mapped_column(String(100))
    icon: Mapped[str | None] = mapped_column(String(100), nullable=True)


class Service(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "services"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    title: Mapped[str] = mapped_column(String(255))
    subtitle: Mapped[str | None] = mapped_column(String(255), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    image_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    featured: Mapped[bool] = mapped_column(Boolean, default=False)


class Qualification(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "qualifications"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    title: Mapped[str] = mapped_column(String(255))
    institution: Mapped[str | None] = mapped_column(String(255), nullable=True)
    year: Mapped[str | None] = mapped_column(String(20), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    icon: Mapped[str | None] = mapped_column(String(100), nullable=True)


class Education(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "education"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    degree: Mapped[str] = mapped_column(String(255))
    institution: Mapped[str] = mapped_column(String(255))
    period: Mapped[str | None] = mapped_column(String(100), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)


class Experience(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "experience"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    role: Mapped[str] = mapped_column(String(255))
    organization: Mapped[str] = mapped_column(String(255))
    period: Mapped[str | None] = mapped_column(String(100), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    current: Mapped[bool] = mapped_column(Boolean, default=False)


class Organization(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "organizations"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(255))
    role: Mapped[str | None] = mapped_column(String(255), nullable=True)
    url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    logo_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)


class Testimonial(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "testimonials"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    quote: Mapped[str] = mapped_column(Text)
    author_name: Mapped[str] = mapped_column(String(255))
    author_role: Mapped[str | None] = mapped_column(String(255), nullable=True)
    rating: Mapped[int] = mapped_column(Integer, default=5)
    photo_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    featured: Mapped[bool] = mapped_column(Boolean, default=False)


class MediaAsset(Base, TimestampMixin):
    __tablename__ = "media_assets"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    filename: Mapped[str] = mapped_column(String(255))
    original_name: Mapped[str] = mapped_column(String(255))
    mime_type: Mapped[str] = mapped_column(String(100))
    size_bytes: Mapped[int] = mapped_column(Integer)
    alt_text: Mapped[str | None] = mapped_column(String(500), nullable=True)
    width: Mapped[int | None] = mapped_column(Integer, nullable=True)
    height: Mapped[int | None] = mapped_column(Integer, nullable=True)


class Video(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "videos"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    title: Mapped[str] = mapped_column(String(255))
    platform: Mapped[str] = mapped_column(String(50))
    embed_url: Mapped[str] = mapped_column(String(1000))
    thumbnail_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)


class GalleryItem(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "gallery_items"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    caption: Mapped[str | None] = mapped_column(String(500), nullable=True)
    image_id: Mapped[int] = mapped_column(ForeignKey("media_assets.id"))


class SocialLink(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "social_links"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    platform: Mapped[str] = mapped_column(String(50))
    label: Mapped[str | None] = mapped_column(String(255), nullable=True)
    url: Mapped[str] = mapped_column(String(1000))
    enabled: Mapped[bool] = mapped_column(Boolean, default=True)


class Location(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "locations"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(255))
    address: Mapped[str] = mapped_column(Text)
    map_embed_url: Mapped[str | None] = mapped_column(String(2000), nullable=True)
    map_url: Mapped[str | None] = mapped_column(String(2000), nullable=True)
    consultation_days: Mapped[str | None] = mapped_column(String(255), nullable=True)
    hours: Mapped[list[dict[str, str]] | None] = mapped_column(JSON, nullable=True)
    phone: Mapped[str | None] = mapped_column(String(50), nullable=True)
    is_primary: Mapped[bool] = mapped_column(Boolean, default=False)


class ContactSettings(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "contact_settings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    phone: Mapped[str | None] = mapped_column(String(50), nullable=True)
    email: Mapped[str | None] = mapped_column(String(255), nullable=True)
    whatsapp: Mapped[str | None] = mapped_column(String(50), nullable=True)
    review_url: Mapped[str | None] = mapped_column(String(2000), nullable=True)
    form_enabled: Mapped[bool] = mapped_column(Boolean, default=True)
    form_success_message: Mapped[str] = mapped_column(String(500), default="Thank you for your message.")
    notification_email: Mapped[str | None] = mapped_column(String(255), nullable=True)


class CtaSettings(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "cta_settings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    headline: Mapped[str] = mapped_column(String(255))
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    primary_label: Mapped[str] = mapped_column(String(100), default="Get in Touch")
    primary_action: Mapped[str] = mapped_column(String(50), default="contact")
    primary_value: Mapped[str | None] = mapped_column(String(500), nullable=True)
    trust_badges: Mapped[list[str] | None] = mapped_column(JSON, nullable=True)


class NavigationItem(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "navigation_items"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    label: Mapped[str] = mapped_column(String(100))
    target: Mapped[str] = mapped_column(String(100))
    visible: Mapped[bool] = mapped_column(Boolean, default=True)


class FooterSettings(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "footer_settings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    about_text: Mapped[str | None] = mapped_column(Text, nullable=True)
    copyright_text: Mapped[str | None] = mapped_column(String(500), nullable=True)
    columns: Mapped[list[dict[str, str]] | None] = mapped_column(JSON, nullable=True)


class SeoSettings(Base, TimestampMixin, PublishableMixin):
    __tablename__ = "seo_settings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    page_title: Mapped[str] = mapped_column(String(255))
    meta_description: Mapped[str] = mapped_column(String(500))
    keywords: Mapped[str | None] = mapped_column(String(500), nullable=True)
    canonical_url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    og_title: Mapped[str | None] = mapped_column(String(255), nullable=True)
    og_description: Mapped[str | None] = mapped_column(String(500), nullable=True)
    og_image_id: Mapped[int | None] = mapped_column(ForeignKey("media_assets.id"), nullable=True)
    schema_type: Mapped[str] = mapped_column(String(50), default="Person")
    structured_data: Mapped[dict[str, str] | None] = mapped_column(JSON, nullable=True)


class ContactInquiry(Base, TimestampMixin):
    __tablename__ = "contact_inquiries"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(255))
    email: Mapped[str] = mapped_column(String(255))
    phone: Mapped[str | None] = mapped_column(String(50), nullable=True)
    message: Mapped[str] = mapped_column(Text)
    status: Mapped[str] = mapped_column(String(20), default="new")
    ip_address: Mapped[str | None] = mapped_column(String(50), nullable=True)


class AuditLog(Base):
    __tablename__ = "audit_logs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int | None] = mapped_column(ForeignKey("admin_users.id"), nullable=True)
    action: Mapped[str] = mapped_column(String(100))
    entity_type: Mapped[str | None] = mapped_column(String(100), nullable=True)
    entity_id: Mapped[int | None] = mapped_column(Integer, nullable=True)
    details: Mapped[dict[str, str] | None] = mapped_column(JSON, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=lambda: datetime.now(UTC))


class ContentRevision(Base, TimestampMixin):
    __tablename__ = "content_revisions"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    entity_type: Mapped[str] = mapped_column(String(100))
    entity_id: Mapped[int] = mapped_column(Integer)
    snapshot: Mapped[dict[str, object]] = mapped_column(JSON)
    created_by: Mapped[int | None] = mapped_column(ForeignKey("admin_users.id"), nullable=True)
