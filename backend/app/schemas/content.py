from pydantic import BaseModel, EmailStr, Field


class ContactFormRequest(BaseModel):
    name: str = Field(min_length=2, max_length=255)
    email: EmailStr
    phone: str | None = Field(default=None, max_length=50)
    message: str = Field(min_length=10, max_length=5000)


class ProfileUpdate(BaseModel):
    display_name: str | None = None
    professional_title: str | None = None
    headline: str | None = None
    tagline: str | None = None
    short_bio: str | None = None
    long_bio: str | None = None
    specializations: list[str] | None = None
    hero_badge_text: str | None = None
    hero_secondary_badge: str | None = None
    registration_number: str | None = None
    profile_photo_id: int | None = None
    hero_image_id: int | None = None
    cv_media_id: int | None = None
    status: str | None = None


class SectionUpdate(BaseModel):
    title: str | None = None
    subtitle: str | None = None
    visible: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class StatisticCreate(BaseModel):
    label: str
    value: str
    icon: str | None = None
    sort_order: int = 0
    status: str = "draft"


class StatisticUpdate(BaseModel):
    label: str | None = None
    value: str | None = None
    icon: str | None = None
    sort_order: int | None = None
    status: str | None = None


class ServiceCreate(BaseModel):
    title: str
    subtitle: str | None = None
    description: str | None = None
    image_id: int | None = None
    featured: bool = False
    sort_order: int = 0
    status: str = "draft"


class ServiceUpdate(BaseModel):
    title: str | None = None
    subtitle: str | None = None
    description: str | None = None
    image_id: int | None = None
    featured: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class QualificationCreate(BaseModel):
    title: str
    institution: str | None = None
    year: str | None = None
    description: str | None = None
    icon: str | None = None
    sort_order: int = 0
    status: str = "draft"


class QualificationUpdate(BaseModel):
    title: str | None = None
    institution: str | None = None
    year: str | None = None
    description: str | None = None
    icon: str | None = None
    sort_order: int | None = None
    status: str | None = None


class ExperienceCreate(BaseModel):
    role: str
    organization: str
    period: str | None = None
    description: str | None = None
    current: bool = False
    sort_order: int = 0
    status: str = "draft"


class ExperienceUpdate(BaseModel):
    role: str | None = None
    organization: str | None = None
    period: str | None = None
    description: str | None = None
    current: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class TestimonialCreate(BaseModel):
    quote: str
    author_name: str
    author_role: str | None = None
    rating: int = 5
    photo_id: int | None = None
    featured: bool = False
    sort_order: int = 0
    status: str = "draft"


class TestimonialUpdate(BaseModel):
    quote: str | None = None
    author_name: str | None = None
    author_role: str | None = None
    rating: int | None = None
    photo_id: int | None = None
    featured: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class VideoCreate(BaseModel):
    title: str
    platform: str
    embed_url: str
    thumbnail_id: int | None = None
    sort_order: int = 0
    status: str = "draft"


class VideoUpdate(BaseModel):
    title: str | None = None
    platform: str | None = None
    embed_url: str | None = None
    thumbnail_id: int | None = None
    sort_order: int | None = None
    status: str | None = None


class SocialLinkCreate(BaseModel):
    platform: str
    label: str | None = None
    url: str
    enabled: bool = True
    sort_order: int = 0
    status: str = "draft"


class SocialLinkUpdate(BaseModel):
    platform: str | None = None
    label: str | None = None
    url: str | None = None
    enabled: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class LocationCreate(BaseModel):
    name: str
    address: str
    map_embed_url: str | None = None
    map_url: str | None = None
    consultation_days: str | None = None
    hours: list[dict[str, str]] | None = None
    phone: str | None = None
    is_primary: bool = False
    sort_order: int = 0
    status: str = "draft"


class LocationUpdate(BaseModel):
    name: str | None = None
    address: str | None = None
    map_embed_url: str | None = None
    map_url: str | None = None
    consultation_days: str | None = None
    hours: list[dict[str, str]] | None = None
    phone: str | None = None
    is_primary: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class ContactSettingsUpdate(BaseModel):
    phone: str | None = None
    email: str | None = None
    whatsapp: str | None = None
    review_url: str | None = None
    form_enabled: bool | None = None
    form_success_message: str | None = None
    notification_email: str | None = None
    status: str | None = None


class SeoSettingsUpdate(BaseModel):
    page_title: str | None = None
    meta_description: str | None = None
    keywords: str | None = None
    canonical_url: str | None = None
    og_title: str | None = None
    og_description: str | None = None
    og_image_id: int | None = None
    schema_type: str | None = None
    structured_data: dict[str, str] | None = None
    status: str | None = None


class ThemeSettingsUpdate(BaseModel):
    primary_color: str | None = None
    accent_color: str | None = None
    background_color: str | None = None
    heading_font: str | None = None
    body_font: str | None = None


class CtaSettingsUpdate(BaseModel):
    headline: str | None = None
    description: str | None = None
    primary_label: str | None = None
    primary_action: str | None = None
    primary_value: str | None = None
    trust_badges: list[str] | None = None
    status: str | None = None


class NavigationItemCreate(BaseModel):
    label: str
    target: str
    visible: bool = True
    sort_order: int = 0
    status: str = "draft"


class NavigationItemUpdate(BaseModel):
    label: str | None = None
    target: str | None = None
    visible: bool | None = None
    sort_order: int | None = None
    status: str | None = None


class FooterSettingsUpdate(BaseModel):
    about_text: str | None = None
    copyright_text: str | None = None
    columns: list[dict[str, str]] | None = None
    status: str | None = None


class SiteSettingsUpdate(BaseModel):
    site_name: str | None = None
    tagline: str | None = None
    logo_media_id: int | None = None
    favicon_media_id: int | None = None
    demo_content_active: bool | None = None


class GalleryItemCreate(BaseModel):
    caption: str | None = None
    image_id: int
    sort_order: int = 0
    status: str = "draft"


class GalleryItemUpdate(BaseModel):
    caption: str | None = None
    image_id: int | None = None
    sort_order: int | None = None
    status: str | None = None


class OrganizationCreate(BaseModel):
    name: str
    role: str | None = None
    url: str | None = None
    logo_id: int | None = None
    sort_order: int = 0
    status: str = "draft"


class OrganizationUpdate(BaseModel):
    name: str | None = None
    role: str | None = None
    url: str | None = None
    logo_id: int | None = None
    sort_order: int | None = None
    status: str | None = None


class ReorderItem(BaseModel):
    id: int
    sort_order: int


class ReorderRequest(BaseModel):
    items: list[ReorderItem]
