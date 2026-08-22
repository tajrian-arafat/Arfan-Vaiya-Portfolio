#!/usr/bin/env python3
"""Generate Architecture PDF from structured content."""

from __future__ import annotations

from datetime import date
from pathlib import Path

from fpdf import FPDF

OUTPUT = Path(__file__).resolve().parents[1] / "docs" / "architecture" / "Architecture-Document.pdf"


class ArchitecturePDF(FPDF):
    def header(self) -> None:
        if self.page_no() > 1:
            self.set_font("Helvetica", "I", 8)
            self.set_text_color(100, 100, 100)
            self.cell(0, 8, "Personal Brand Portfolio Platform - Architecture v1.0.0", align="C")
            self.ln(4)

    def footer(self) -> None:
        self.set_y(-15)
        self.set_font("Helvetica", "I", 8)
        self.set_text_color(120, 120, 120)
        self.cell(0, 10, f"Page {self.page_no()}", align="C")

    def chapter_title(self, num: str, title: str) -> None:
        self.ln(4)
        self.set_font("Helvetica", "B", 14)
        self.set_text_color(11, 47, 105)
        self.set_x(self.l_margin)
        self.multi_cell(self.epw, 8, f"{num}. {title}")
        self.ln(2)

    def body_text(self, text: str) -> None:
        self.set_font("Helvetica", "", 10)
        self.set_text_color(30, 30, 30)
        self.set_x(self.l_margin)
        self.multi_cell(self.epw, 5, text)
        self.ln(2)

    def bullet(self, text: str) -> None:
        self.set_font("Helvetica", "", 10)
        self.set_text_color(30, 30, 30)
        self.set_x(self.l_margin)
        self.multi_cell(self.epw, 5, f"  - {text}")


def add_table(pdf: ArchitecturePDF, headers: list[str], rows: list[list[str]], col_widths: list[int]) -> None:
    pdf.set_font("Helvetica", "B", 9)
    pdf.set_fill_color(230, 235, 245)
    for i, h in enumerate(headers):
        pdf.cell(col_widths[i], 7, h, border=1, fill=True)
    pdf.ln()
    pdf.set_font("Helvetica", "", 8)
    for row in rows:
        max_lines = 1
        cell_lines: list[list[str]] = []
        for i, cell in enumerate(row):
            lines = pdf.multi_cell(col_widths[i], 5, cell, dry_run=True, output="LINES")
            cell_lines.append(lines)
            max_lines = max(max_lines, len(lines))
        row_h = max_lines * 5
        x_start = pdf.get_x()
        y_start = pdf.get_y()
        if y_start + row_h > 270:
            pdf.add_page()
            y_start = pdf.get_y()
            x_start = pdf.l_x
        for i, cell in enumerate(row):
            x = x_start + sum(col_widths[:i])
            pdf.set_xy(x, y_start)
            pdf.multi_cell(col_widths[i], 5, cell, border=1)
        pdf.set_xy(x_start, y_start + row_h)


def build_pdf() -> None:
    pdf = ArchitecturePDF()
    pdf.set_auto_page_break(auto=True, margin=20)
    pdf.add_page()

    # Cover
    pdf.set_font("Helvetica", "B", 24)
    pdf.set_text_color(11, 47, 105)
    pdf.ln(40)
    pdf.multi_cell(0, 12, "Personal Brand Portfolio Platform", align="C")
    pdf.ln(6)
    pdf.set_font("Helvetica", "", 16)
    pdf.set_text_color(60, 60, 60)
    pdf.multi_cell(0, 10, "System Architecture & Implementation Plan", align="C")
    pdf.ln(20)
    pdf.set_font("Helvetica", "", 11)
    pdf.multi_cell(0, 7, f"Version: 1.0.0\nDate: {date.today().isoformat()}\nStatus: AWAITING APPROVAL", align="C")
    pdf.ln(30)
    pdf.set_font("Helvetica", "I", 10)
    pdf.multi_cell(
        0,
        6,
        "CURRENT PHASE: Free / local / non-billable development\n"
        "FUTURE PHASE: Paid production services (documented, NOT activated)",
        align="C",
    )

    # TOC
    pdf.add_page()
    pdf.set_font("Helvetica", "B", 16)
    pdf.set_text_color(11, 47, 105)
    pdf.cell(0, 10, "Table of Contents")
    pdf.ln(10)
    toc = [
        "1. Executive Summary",
        "2. Reference Website Analysis",
        "3. Product Vision",
        "4. Information Architecture",
        "5. Feature Inventory",
        "6. User Roles",
        "7. CMS Architecture",
        "8. Content Model",
        "9. Placeholder Data Strategy",
        "10. Admin Panel Architecture",
        "11. Public Website Architecture",
        "12. Flutter Architecture",
        "13. Backend Architecture",
        "14. Database Design",
        "15. API Design",
        "16. Authentication & RBAC",
        "17. Media Architecture",
        "18. SEO Architecture",
        "19. Internationalization",
        "20. Security",
        "21. Testing Strategy",
        "22. CI/CD",
        "23. Deployment Architecture",
        "24. Cost Analysis",
        "25. Deferred Paid Services Register",
        "26. Scaling Strategy",
        "27. Risks",
        "28. Architecture Decision Records",
        "29. Architecture Self-Critique",
        "30. Deployment-Readiness Criteria",
        "31. Final Recommendation",
        "32. Approval Section",
    ]
    pdf.set_font("Helvetica", "", 10)
    for item in toc:
        pdf.cell(0, 6, item)
        pdf.ln(5)

    # 1 Executive Summary
    pdf.add_page()
    pdf.chapter_title("1", "Executive Summary")
    pdf.body_text(
        "This document defines the architecture for a dynamic personal professional portfolio platform "
        "with a full admin CMS. Content is separated from code: identity, copy, media, sections, and SEO "
        "are database-driven and editable without source changes."
    )
    add_table(
        pdf,
        ["Layer", "Technology"],
        [
            ["Public + Admin UI", "Flutter Web (dual entry points)"],
            ["State management", "Riverpod"],
            ["Backend API", "FastAPI (Python)"],
            ["Database", "PostgreSQL (Docker locally)"],
            ["API style", "REST + OpenAPI"],
            ["Auth", "JWT + bcrypt"],
            ["Media", "Local filesystem (abstracted)"],
            ["Repository", "Monorepo"],
        ],
        [60, 120],
    )

    # 2 Reference Analysis
    pdf.add_page()
    pdf.chapter_title("2", "Reference Website Analysis")
    pdf.body_text("Reference: https://drsushmitaroy.com/ - inspiration only, NOT a clone target.")
    pdf.body_text("Sections observed: sticky nav, hero with stats, contact/appointment block, about, services grid, "
                  "Facebook video embeds, qualifications cards, testimonial carousel, CTA banner, footer with schedule.")
    pdf.body_text("Improvements: CMS-driven content, profession-agnostic terminology, premium distinct design, "
                  "configurable sections, hybrid SEO for Flutter Web, full admin panel.")

    # 3-4 Product & IA
    pdf.add_page()
    pdf.chapter_title("3", "Product Vision")
    pdf.body_text(
        "Reusable platform for doctors, lawyers, engineers, consultants, academics, executives, and other "
        "personal brands. MVP: public Flutter Web + secure admin CMS + draft/preview/publish at $0 dev cost."
    )
    pdf.chapter_title("4", "Information Architecture")
    pdf.body_text("Structured CMS (NOT page builder). Default sections: hero, contact_strip, about, statistics, "
                  "services, experience, qualifications, organizations, media_videos, testimonials, gallery, "
                  "locations, cta_banner, contact_form. Admins enable/disable and reorder.")

    # 5-8 Features & CMS
    pdf.add_page()
    pdf.chapter_title("5", "Feature Inventory")
    pdf.bullet("Public: responsive single-page portfolio, contact form, video embeds, social links, CV download")
    pdf.bullet("Admin: dashboard, typed editors, media library, SEO, theme, preview/publish, inquiry inbox")
    pdf.bullet("Backend: REST API, JWT auth, RBAC, rate limiting, seed/reset commands")
    pdf.chapter_title("6", "User Roles")
    add_table(
        pdf,
        ["Role", "Permissions"],
        [
            ["SUPER_ADMIN", "All content + users + system settings"],
            ["ADMIN", "All content + site settings"],
            ["EDITOR", "Content CRUD + media (no user management)"],
        ],
        [40, 140],
    )
    pdf.chapter_title("7", "CMS Architecture")
    pdf.body_text(
        "Flutter Admin -> FastAPI REST (JWT) -> PostgreSQL + local media. "
        "Workflow: draft -> preview (signed token) -> publish. Public API returns published content only."
    )
    pdf.chapter_title("8", "Content Model")
    pdf.body_text(
        "Entities: site_settings, profile, theme_settings, sections, statistics, services, qualifications, "
        "education, experience, organizations, testimonials, media_assets, videos, gallery_items, social_links, "
        "locations, contact_settings, cta_settings, navigation_items, footer_settings, seo_settings, "
        "contact_inquiries, content_revisions, audit_logs, admin_users."
    )

    # 9-12
    pdf.add_page()
    pdf.chapter_title("9", "Placeholder Data Strategy")
    pdf.body_text(
        "Seed script loads DEMO/PLACEHOLDER content (e.g. Dr. Example Name). reseed and clear_demo CLI commands. "
        "Never hard-coded in Flutter source."
    )
    pdf.chapter_title("10", "Admin Panel Architecture")
    pdf.body_text(
        "Decision: monorepo with dual Flutter entry points - main_public.dart (minimal bundle) and "
        "main_admin.dart (full CMS). Shared packages for models, API client, UI kit."
    )
    pdf.chapter_title("11", "Public Website Architecture")
    pdf.body_text(
        "SectionRenderer widgets driven by section registry. Aggregated /api/public/page endpoint. "
        "Client cache with stale-while-revalidate. Breakpoints: 360, 600, 900, 1200, 1600 px."
    )
    pdf.chapter_title("12", "Flutter Architecture")
    pdf.body_text(
        "Monorepo: apps/portfolio, packages/api_client, packages/models, packages/ui_kit, backend/. "
        "Riverpod state management. Feature modules: public, admin, auth."
    )

    # 13-18 Backend, DB, API, Auth, Media, SEO
    pdf.add_page()
    pdf.chapter_title("13", "Backend Architecture")
    pdf.body_text("FastAPI modular monolith: models, schemas, api/public, api/admin, services, repositories, cli. "
                  "Selected for OpenAPI, async I/O, Pydantic validation, developer productivity.")
    pdf.chapter_title("14", "Database Design")
    pdf.body_text("PostgreSQL 16 via Docker. Alembic migrations. Indexes on status+sort_order, unique email.")
    pdf.chapter_title("15", "API Design")
    pdf.body_text("REST with consistent data/error envelopes. Key endpoints: GET /api/public/page, "
                  "POST /api/public/contact, POST /api/admin/auth/login, CRUD /api/admin/{resource}, "
                  "POST /api/admin/media/upload, POST /api/admin/publish.")
    pdf.chapter_title("16", "Authentication & RBAC")
    pdf.body_text("bcrypt passwords, JWT access (15m) + refresh (7d, rotated), rate limiting, account lockout.")
    pdf.chapter_title("17", "Media Architecture")
    pdf.body_text("MediaStorage interface. LocalMediaStorage MVP. Max 10MB images, 50MB PDF. MIME validation.")
    pdf.chapter_title("18", "SEO Architecture")
    pdf.body_text(
        "Hybrid lite (no second frontend): FastAPI injects meta into index.html, JSON-LD from CMS, "
        "sitemap.xml and robots.txt from API. Future: prerender service if needed."
    )

    # 19-25
    pdf.add_page()
    pdf.chapter_title("19", "Internationalization")
    pdf.body_text("JSONB i18n fields (en/bn). English UI in MVP. Schema ready for future locale tabs.")
    pdf.chapter_title("20", "Security")
    pdf.body_text("bcrypt, JWT, RBAC, Pydantic validation, SQLAlchemy parameterized queries, CSP, rate limiting, "
                  "audit logs, secrets in env vars only.")
    pdf.chapter_title("21", "Testing Strategy")
    pdf.body_text("Flutter: unit, widget, integration. Backend: pytest API tests. E2E: admin edit -> preview -> "
                  "publish -> public verification.")
    pdf.chapter_title("22", "CI/CD")
    pdf.body_text("GitHub Actions: lint, test, build, artifact. Manual deployment gate. No paid CI.")
    pdf.chapter_title("23", "Deployment Architecture")
    pdf.body_text("Documented NOT activated. Docker Compose for local. Future: static hosting + managed PG + S3.")
    pdf.chapter_title("24", "Cost Analysis")
    add_table(
        pdf,
        ["Phase", "Cost"],
        [
            ["Current development", "$0"],
            ["Future 100 visitors/mo", "$5-15"],
            ["Future 1,000 visitors/mo", "$15-40"],
            ["Future 10,000 visitors/mo", "$40-120"],
            ["Future 100,000 visitors/mo", "$150-500"],
        ],
        [80, 100],
    )

    # 25 Deferred Services
    pdf.add_page()
    pdf.chapter_title("25", "Deferred Paid Services Register")
    add_table(
        pdf,
        ["Service", "Current Alt.", "Trigger", "Est. Cost"],
        [
            ["S3/R2 storage", "Local FS", ">1GB media", "$5+/mo"],
            ["SendGrid/Resend", "Mock email", "Production", "$0-20/mo"],
            ["Managed PostgreSQL", "Docker", "Production", "$7+/mo"],
            ["Domain", "localhost", "Go-live", "~$12/yr"],
            ["Prerender.io", "Meta inject", "SEO audit", "$0-50/mo"],
            ["Sentry", "Logs", "Production", "$0-26/mo"],
        ],
        [40, 40, 40, 40],
    )
    pdf.body_text("No deferred service may be activated without explicit approval.")

    # 26-29
    pdf.add_page()
    pdf.chapter_title("26", "Scaling Strategy")
    pdf.body_text("Phase 1: single server. Phase 2: CDN + PgBouncer. Phase 3: read replicas. Phase 4: extract media service.")
    pdf.chapter_title("27", "Risks")
    add_table(
        pdf,
        ["Risk", "Mitigation"],
        [
            ["Flutter Web SEO", "Hybrid meta injection + future prerender"],
            ["Scope creep", "Strict MVP + deferred register"],
            ["Admin complexity", "Typed editors + completeness dashboard"],
        ],
        [70, 110],
    )
    pdf.chapter_title("28", "Architecture Decision Records")
    pdf.bullet("ADR-001: Flutter primary frontend (Accepted)")
    pdf.bullet("ADR-002: FastAPI backend (Accepted)")
    pdf.bullet("ADR-003: PostgreSQL (Accepted)")
    pdf.bullet("ADR-004: REST over GraphQL (Accepted)")
    pdf.bullet("ADR-005: Riverpod (Accepted)")
    pdf.bullet("ADR-006: Structured CMS over page builder (Accepted)")
    pdf.bullet("ADR-007: Monorepo (Accepted)")
    pdf.bullet("ADR-008: Hybrid SEO meta injection (Accepted)")

    # Technology Decision Matrix
    pdf.add_page()
    pdf.chapter_title("59", "Technology Decision Matrix")
    add_table(
        pdf,
        ["Category", "Option A", "Option B", "Option C", "Winner", "Why"],
        [
            ["Frontend", "Flutter", "Next.js", "Vue", "Flutter", "Required; cross-platform"],
            ["Backend", "FastAPI", "NestJS", "Django", "FastAPI", "OpenAPI, async, light"],
            ["Database", "PostgreSQL", "MongoDB", "SQLite only", "PostgreSQL", "Relational CMS"],
            ["API", "REST", "GraphQL", "Hybrid", "REST", "CRUD simplicity"],
            ["State mgmt", "Riverpod", "Bloc", "Provider", "Riverpod", "Type-safe async"],
            ["Admin UI", "Dual entry", "Single app", "Separate repo", "Dual entry", "Bundle size"],
            ["Auth", "JWT", "Session cookies", "OAuth only", "JWT", "SPA-friendly"],
            ["Media", "Local FS", "S3 now", "DB blobs", "Local FS", "$0 dev cost"],
            ["SEO", "Meta inject", "Prerender now", "Next.js SSR", "Meta inject", "No 2nd frontend"],
            ["Monorepo", "Yes", "Multi-repo", "-", "Monorepo", "Shared models, one CI"],
        ],
        [22, 22, 22, 22, 22, 50],
    )

    # 29 Self-critique
    pdf.add_page()
    pdf.chapter_title("29", "Architecture Self-Critique")
    pdf.bullet("Not over-engineered: structured CMS beats page builder for this use case")
    pdf.bullet("Profession-agnostic: generic labels, configurable terminology")
    pdf.bullet("Zero paid services in dev: Docker + local storage + mock email")
    pdf.bullet("Draft isolation: status field + preview token")
    pdf.bullet("Distinct visual identity from reference site")
    pdf.bullet("Revision after critique: aggregated /public/page, dual entry points, JSONB i18n")

    pdf.chapter_title("30", "Deployment-Readiness Criteria")
    pdf.body_text("All features tested, security audit, SEO verified, placeholder replaced, secrets configured, "
                  "owner approval before any production deployment.")

    pdf.chapter_title("31", "Final Recommendation")
    pdf.body_text(
        "Proceed with implementation: Flutter (dual entry) + FastAPI + PostgreSQL + structured CMS + "
        "hybrid SEO + local-first $0 development. Phases 1-14 per implementation plan."
    )

    # Approval
    pdf.add_page()
    pdf.chapter_title("32", "Approval Section")
    pdf.set_font("Helvetica", "B", 12)
    pdf.set_text_color(180, 80, 0)
    pdf.multi_cell(0, 8, "STATUS: AWAITING YOUR APPROVAL")
    pdf.ln(4)
    pdf.set_font("Helvetica", "", 10)
    pdf.set_text_color(30, 30, 30)
    pdf.body_text(
        "Please reply with APPROVED to proceed with full implementation (Phases 1-14), "
        "APPROVED WITH CHANGES to list modifications, or REJECTED with concerns."
    )
    pdf.body_text("Decision gates requiring confirmation:")
    pdf.bullet("SEO hybrid approach (meta injection, no separate SSR frontend)")
    pdf.bullet("FastAPI + PostgreSQL stack")
    pdf.bullet("Dual Flutter entry points for public vs admin")
    pdf.ln(10)
    pdf.body_text("The website will NOT be deployed. No paid services activated. No billing enabled.")

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    pdf.output(str(OUTPUT))
    print(f"Generated: {OUTPUT}")


if __name__ == "__main__":
    build_pdf()
