# Personal Brand Portfolio Platform

A production-ready dynamic personal professional portfolio with a full admin CMS.

> **New here?** Read **[START_HERE.md](START_HERE.md)** — explains Swagger vs the actual website and localhost links.

**Stack:** Flutter Web + FastAPI + SQLite/PostgreSQL

## Features

- CMS-driven public portfolio (all content from API/database)
- Admin panel for profile, services, qualifications, experience, testimonials, media, SEO
- Draft → Preview → Publish workflow
- Role-based access (Super Admin, Admin, Editor)
- Demo/placeholder seed data (clearly marked)
- Responsive premium UI design
- Local media storage (S3-ready abstraction)

## Documentation

| Document | Description |
|----------|-------------|
| [Setup Guide](docs/SETUP.md) | Local development instructions |
| [Architecture (Markdown)](docs/architecture/ARCHITECTURE.md) | Full system architecture |
| [Architecture (PDF)](docs/architecture/Architecture-Document.pdf) | PDF with table of contents |
| [Reference Analysis](docs/architecture/reference-analysis.md) | drsushmitaroy.com analysis |

## Repository Structure

```
apps/portfolio/     Flutter public + admin apps
backend/            FastAPI REST API + CMS
docs/               Architecture and setup docs
docker/             Docker configuration
storage/media/      Local media uploads
.github/workflows/  CI pipeline
```

## Quick Start

```bash
# Backend
cd backend && pip install -r requirements.txt
mkdir -p data ../storage/media
PYTHONPATH=. uvicorn app.main:app --reload --port 8000

# Public site
cd apps/portfolio
flutter run -t lib/main_public.dart --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8080

# Admin (admin@example.com / Admin123!)
flutter run -t lib/main_admin.dart --dart-define=ADMIN_APP=true --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8081
```

## Status

- Implementation complete (MVP)
- Tests passing (backend + Flutter)
- **NOT deployed** — deployment-ready configuration provided
- **$0 paid services** — local dev only

## Regenerate Architecture PDF

```bash
python3 scripts/generate_architecture_pdf.py
```
