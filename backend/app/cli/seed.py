"""Seed DEMO / PLACEHOLDER content for development."""

from datetime import UTC, datetime

from sqlalchemy.orm import Session

from app.models import (
    ContactInquiry,
    ContactSettings,
    ContentStatus,
    CtaSettings,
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
    Experience,
    Testimonial,
    ThemeSettings,
    Video,
)
from app.cli.media_seed import ensure_demo_media


def seed_demo_content(db: Session) -> None:
    if db.query(Profile).first():
        return

    db.add(
        SiteSettings(
            site_name="Dr. Example Name — DEMO",
            tagline="Professional Portfolio Platform",
            demo_content_active=True,
        )
    )
    db.add(
        ThemeSettings(
            primary_color="#0B2F69",
            accent_color="#C9A227",
            background_color="#FAF8F5",
        )
    )
    db.add(
        Profile(
            display_name="Dr. Example Name",
            professional_title="Senior Specialist & Consultant",
            headline="Trusted specialist care — compassionate, precise, and patient-first",
            tagline="Board-certified expertise with a personal touch.",
            short_bio=(
                "Dr. Example Name is a senior specialist with over a decade of experience "
                "delivering exceptional outcomes for patients and clients."
            ),
            long_bio=(
                "With advanced training and a commitment to evidence-based practice, "
                "Dr. Example Name combines clinical excellence with genuine compassion. "
                "Every consultation is tailored to individual needs — from first assessment "
                "through long-term care planning.\n\n"
                "This is demo placeholder content. Replace with real biography via the admin CMS."
            ),
            specializations=["Consultation", "Advanced Care", "Preventive Medicine", "Patient Education"],
            hero_badge_text="Accepting new clients",
            hero_secondary_badge="Experienced Professional",
            registration_number="DEMO-00000",
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    sections = [
        ("hero", "Welcome", None, 1),
        ("contact_strip", "Get in Touch", "Reach out today", 2),
        ("about", "About", "Professional introduction", 3),
        ("statistics", "Highlights", "Key achievements", 4),
        ("services", "Services", "Professional services", 5),
        ("experience", "Experience", "Career history", 6),
        ("qualifications", "Qualifications", "Degrees & certifications", 7),
        ("organizations", "Affiliations", "Professional memberships", 8),
        ("media_videos", "Media", "Featured videos", 9),
        ("gallery", "Gallery", "Our practice", 10),
        ("testimonials", "Testimonials", "What patients say", 11),
        ("locations", "Locations", "Visit us", 12),
        ("cta_banner", "Take Action", None, 13),
        ("contact_form", "Contact", "Book a consultation", 14),
    ]
    for key, title, subtitle, order in sections:
        db.add(
            Section(
                key=key,
                title=title,
                subtitle=subtitle,
                sort_order=order,
                visible=True,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    stats = [
        ("12+", "Years Experience", "verified"),
        ("3,000+", "Patients Served", "groups"),
        ("98%", "Satisfaction Rate", "favorite"),
        ("7+", "Specializations", "medical_services"),
    ]
    for i, (value, label, icon) in enumerate(stats):
        db.add(
            Statistic(
                value=value,
                label=label,
                icon=icon,
                sort_order=i,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    services = [
        ("Professional Consultation", "Expert Guidance", "One-on-one consultation tailored to your needs."),
        ("Specialized Assessment", "Detailed Evaluation", "Comprehensive assessment using modern methods."),
        ("Preventive Care Program", "Stay Ahead", "Proactive care planning for long-term wellbeing."),
    ]
    for i, (title, subtitle, description) in enumerate(services):
        db.add(
            Service(
                title=title,
                subtitle=subtitle,
                description=description,
                sort_order=i,
                featured=i == 0,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    qualifications = [
        ("Advanced Professional Degree", "Example University", "2018"),
        ("Board Certification", "National Board", "2020"),
        ("Fellowship Training", "Institute of Excellence", "2021"),
    ]
    for i, (title, institution, year) in enumerate(qualifications):
        db.add(
            Qualification(
                title=title,
                institution=institution,
                year=year,
                sort_order=i,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    db.add(
        Experience(
            role="Senior Consultant",
            organization="Example Medical Center",
            period="2020 — Present",
            description="Leading specialist providing advanced care.",
            current=True,
            sort_order=0,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    testimonials = [
        (
            "Dr. Example Name transformed my care experience. Thorough, kind, and always available when I had questions.",
            "Sarah Mitchell",
            "Long-term Patient",
            5,
        ),
        (
            "The most professional specialist I have consulted. Clear explanations and a genuine commitment to my wellbeing.",
            "James Chen",
            "Consultation Patient",
            5,
        ),
        (
            "Outstanding expertise combined with warmth. I recommend Dr. Example Name without hesitation.",
            "Emily Rodriguez",
            "Preventive Care Patient",
            5,
        ),
    ]
    for i, (quote, name, role, rating) in enumerate(testimonials):
        db.add(
            Testimonial(
                quote=quote,
                author_name=name,
                author_role=role,
                rating=rating,
                sort_order=i,
                featured=True,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    db.add(
        Video(
            title="Meet Dr. Example Name",
            platform="youtube",
            embed_url="https://www.youtube.com/embed/LXb3EKWsInQ",
            sort_order=0,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        Video(
            title="Patient Care Philosophy",
            platform="youtube",
            embed_url="https://www.youtube.com/embed/9No-FiEInLA",
            sort_order=1,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    socials = [
        ("linkedin", "LinkedIn", "https://linkedin.com"),
        ("facebook", "Facebook", "https://facebook.com"),
        ("instagram", "Instagram", "https://instagram.com"),
    ]
    for i, (platform, label, url) in enumerate(socials):
        db.add(
            SocialLink(
                platform=platform,
                label=label,
                url=url,
                sort_order=i,
                enabled=True,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    db.add(
        Location(
            name="Primary Office — DEMO",
            address="123 Example Street, Example City",
            map_embed_url="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3022.215!2d-73.987!3d40.748!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x89c259a9b3117469%3A0xd134e199a405a163!2sEmpire%20State%20Building!5e0!3m2!1sen!2sus!4v1000000000000!5m2!1sen!2sus",
            hours=[
                {"days": "Mon — Fri", "hours": "9:00 AM — 5:00 PM"},
                {"days": "Saturday", "hours": "Closed"},
            ],
            phone="+1 555-0100",
            is_primary=True,
            sort_order=0,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    db.add(
        ContactSettings(
            phone="+1 555-0100",
            email="contact@example.com",
            whatsapp="+1 555-0100",
            form_enabled=True,
            notification_email="admin@example.com",
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        CtaSettings(
            headline="Take the First Step Toward Better Outcomes",
            description="Book a consultation with Dr. Example Name today.",
            primary_label="Book Consultation",
            primary_action="contact",
            trust_badges=["Board Certified", "12+ Years Experience", "3,000+ Patients Served"],
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        FooterSettings(
            about_text="DEMO / PLACEHOLDER CONTENT — Dr. Example Name, Senior Specialist & Consultant.",
            copyright_text="Dr. Example Name. All rights reserved. DEMO CONTENT.",
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        SeoSettings(
            page_title="Dr. Example Name | Senior Specialist & Consultant | DEMO",
            meta_description="DEMO placeholder portfolio. Replace all content via admin CMS.",
            keywords="professional, consultant, specialist, demo",
            canonical_url="http://localhost:8080",
            og_title="Dr. Example Name — Professional Portfolio",
            og_description="Premium personal brand portfolio — demo content.",
            schema_type="Person",
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    nav = [
        ("Home", "hero", 0),
        ("About", "about", 1),
        ("Services", "services", 2),
        ("Media", "media_videos", 3),
        ("Contact", "contact_form", 4),
    ]
    for label, target, order in nav:
        db.add(
            NavigationItem(
                label=label,
                target=target,
                sort_order=order,
                visible=True,
                status=ContentStatus.PUBLISHED.value,
                published_at=datetime.now(UTC),
            )
        )

    db.commit()
    ensure_demo_media(db)


def reseed_demo_content(db: Session) -> None:
    clear_demo_content(db)
    seed_demo_content(db)


def clear_demo_content(db: Session) -> None:
    from app.models import (
        AuditLog,
        ContactInquiry,
        ContentRevision,
        GalleryItem,
        MediaAsset,
        Organization,
        Education,
        RefreshToken,
    )

    models = [
        ContactInquiry,
        ContentRevision,
        AuditLog,
        RefreshToken,
        GalleryItem,
        Organization,
        Education,
        Video,
        SocialLink,
        Location,
        Testimonial,
        Experience,
        Qualification,
        Service,
        Statistic,
        NavigationItem,
        FooterSettings,
        SeoSettings,
        CtaSettings,
        ContactSettings,
        Section,
        Profile,
        ThemeSettings,
        SiteSettings,
        MediaAsset,
    ]
    for model in models:
        db.query(model).delete()
    db.commit()
