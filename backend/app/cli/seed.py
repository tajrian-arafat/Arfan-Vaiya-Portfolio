"""Seed DEMO / PLACEHOLDER content for development."""

from datetime import UTC, datetime

from sqlalchemy.orm import Session

from app.models import (
    ContactSettings,
    ContentStatus,
    CtaSettings,
    FooterSettings,
    Location,
    NavigationItem,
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
            headline="Comprehensive professional care by Dr. Example Name",
            tagline="Compassionate, precise, client-first.",
            short_bio="DEMO / PLACEHOLDER CONTENT — Replace via admin panel.",
            long_bio=(
                "This is placeholder biography content for development. "
                "The real professional's information will be added through the admin CMS."
            ),
            specializations=["Consultation", "Advanced Care", "Preventive Services"],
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
        ("qualifications", "Qualifications", "Credentials", 7),
        ("media_videos", "Media", "Featured videos", 8),
        ("testimonials", "Testimonials", "What clients say", 9),
        ("locations", "Locations", "Office information", 10),
        ("cta_banner", "Take Action", None, 11),
        ("contact_form", "Contact", "Send a message", 12),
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
        ("10+", "Years Experience", "experience"),
        ("1,000+", "Clients Served", "people"),
        ("7+", "Service Areas", "services"),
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
        ("Exceptional care and attention to detail. Highly recommended.", "Client A", "Consultation Client", 5),
        ("Professional, compassionate, and thorough throughout.", "Client B", "Long-term Client", 5),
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
            title="Introduction Video (Placeholder)",
            platform="youtube",
            embed_url="https://www.youtube.com/embed/dQw4w9WgXcQ",
            sort_order=0,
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
            map_embed_url="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d1000!2d0!3d0!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x0%3A0x0!2zMTDCsDAwJzAwLjAiTiAwwrAwMCcwMC4wIkU!5e0!3m2!1sen!2s!4v1000000000000!5m2!1sen!2s",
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
            trust_badges=["10+ Years Experience", "1,000+ Clients Served", "Board Certified"],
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
        ("Contact", "contact_form", 3),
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
