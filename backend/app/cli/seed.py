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
            site_name="Dr. Arfanullah Raihan",
            tagline="Consultant Ophthalmologist · Vision Care Specialist",
            demo_content_active=True,
        )
    )
    db.add(
        ThemeSettings(
            primary_color="#0D3B66",
            accent_color="#00B4D8",
            background_color="#F0F8FF",
        )
    )
    db.add(
        Profile(
            display_name="Dr. Arfanullah Raihan",
            professional_title="Consultant Ophthalmologist",
            headline="Clear vision. Compassionate care.",
            tagline="Expert eye care for every stage of life — from routine exams to advanced surgical treatment.",
            short_bio=(
                "Dr. Arfanullah Raihan is a consultant ophthalmologist dedicated to preserving and restoring "
                "vision with precision, empathy, and the latest evidence-based techniques."
            ),
            long_bio=(
                "With extensive training in medical and surgical ophthalmology, Dr. Arfanullah Raihan "
                "provides comprehensive eye care including cataract management, glaucoma treatment, "
                "diabetic eye disease screening, and pediatric vision services.\n\n"
                "Every patient receives a thorough evaluation, clear explanation of findings, and a "
                "personalized treatment plan designed for long-term eye health."
            ),
            specializations=["Cataract Care", "Glaucoma", "Diabetic Retinopathy", "Pediatric Eye Care", "LASIK Consultation"],
            hero_badge_text="Accepting New Patients",
            hero_secondary_badge="Board-Certified Ophthalmologist",
            registration_number="BMDC-OPH-2018",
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
        ("12+", "Years in Ophthalmology", "verified"),
        ("15,000+", "Eye Exams Performed", "visibility"),
        ("4,500+", "Surgeries Completed", "medical_services"),
        ("98%", "Patient Satisfaction", "favorite"),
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
        ("Comprehensive Eye Exam", "Complete Vision Assessment", "Detailed evaluation of vision, eye pressure, retina, and overall ocular health using modern diagnostic equipment."),
        ("Cataract Surgery & Care", "Restore Clear Vision", "Advanced cataract assessment, surgical planning, and post-operative follow-up for safe, effective outcomes."),
        ("Glaucoma Management", "Protect Your Sight", "Early detection, medical therapy, and long-term monitoring to prevent vision loss from glaucoma."),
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
        ("MBBS", "Dhaka Medical College", "2012"),
        ("FCPS (Ophthalmology)", "Bangladesh College of Physicians and Surgeons", "2018"),
        ("Fellowship — Vitreoretinal Surgery", "National Institute of Ophthalmology", "2020"),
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
            role="Consultant Ophthalmologist",
            organization="Vision Care Eye Hospital",
            period="2018 — Present",
            description="Leading cataract, glaucoma, and retinal clinics with focus on patient-centred surgical outcomes.",
            current=True,
            sort_order=0,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    testimonials = [
        (
            "Dr. Raihan explained my cataract surgery clearly and the results exceeded my expectations. I can read again without strain.",
            "Fatima Begum",
            "Cataract Surgery Patient",
            5,
        ),
        (
            "Professional, gentle, and thorough. My glaucoma is well controlled thanks to his careful monitoring.",
            "Karim Hassan",
            "Glaucoma Patient",
            5,
        ),
        (
            "Brought my child for a vision check — Dr. Arfanullah was patient, kind, and very knowledgeable.",
            "Nusrat Jahan",
            "Parent · Pediatric Patient",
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
            title="Welcome to Dr. Arfanullah Raihan's Eye Clinic",
            platform="youtube",
            embed_url="https://www.youtube.com/embed/LXb3EKWsInQ",
            sort_order=0,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        Video(
            title="Understanding Cataract Surgery",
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
            name="Vision Care Eye Clinic — Main Chamber",
            address="House 12, Road 5, Dhanmondi, Dhaka 1205, Bangladesh",
            map_embed_url="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3022.215!2d-73.987!3d40.748!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x89c259a9b3117469%3A0xd134e199a405a163!2sEmpire%20State%20Building!5e0!3m2!1sen!2sus!4v1000000000000!5m2!1sen!2sus",
            hours=[
                {"days": "Mon — Fri", "hours": "9:00 AM — 5:00 PM"},
                {"days": "Saturday", "hours": "Closed"},
            ],
            phone="+880 1712-345678",
            is_primary=True,
            sort_order=0,
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )

    db.add(
        ContactSettings(
            phone="+880 1712-345678",
            email="dr.arfanullah@visioncare.example",
            whatsapp="+8801712345678",
            form_enabled=True,
            notification_email="admin@example.com",
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        CtaSettings(
            headline="Protect Your Vision — Book an Appointment Today",
            description="Schedule a consultation with Dr. Arfanullah Raihan for expert eye care.",
            primary_label="Book Appointment",
            primary_action="contact_form",
            trust_badges=["Board Certified", "12+ Years Experience", "15,000+ Eye Exams"],
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        FooterSettings(
            about_text="Dr. Arfanullah Raihan — Consultant Ophthalmologist providing comprehensive medical and surgical eye care.",
            copyright_text="© Dr. Arfanullah Raihan. All rights reserved.",
            status=ContentStatus.PUBLISHED.value,
            published_at=datetime.now(UTC),
        )
    )
    db.add(
        SeoSettings(
            page_title="Dr. Arfanullah Raihan | Consultant Ophthalmologist | Eye Care Specialist",
            meta_description="Consultant ophthalmologist Dr. Arfanullah Raihan — cataract surgery, glaucoma, diabetic eye care, and comprehensive vision services in Dhaka.",
            keywords="ophthalmologist, eye doctor, cataract, glaucoma, eye exam, Dhaka, Dr. Arfanullah Raihan",
            canonical_url="http://localhost:8080",
            og_title="Dr. Arfanullah Raihan — Consultant Ophthalmologist",
            og_description="Expert eye care with compassion. Book your appointment today.",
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
