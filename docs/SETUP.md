# Local Setup Guide

## Prerequisites

- Python 3.12+
- Flutter 3.x (stable) with web support
- Optional: Docker for PostgreSQL

## Quick Start (SQLite — $0 cost)

### 1. Backend API

```bash
cd backend
pip install -r requirements.txt
mkdir -p data ../storage/media
cp .env.example .env
PYTHONPATH=. uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

API docs: http://localhost:8000/docs

**Default admin credentials (development only):**
- Email: `admin@example.com`
- Password: `Admin123!`

Demo/placeholder content is seeded automatically on first run.

### 2. Public Website (Flutter Web)

```bash
cd apps/portfolio
flutter pub get
flutter run -t lib/main_public.dart --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8080
```

Public site: http://localhost:8080

### 3. Admin CMS (Flutter Web)

```bash
cd apps/portfolio
flutter run -t lib/main_admin.dart --dart-define=ADMIN_APP=true --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8081
```

Admin panel: http://localhost:8081

## Production Builds

```bash
# Public site
cd apps/portfolio
flutter build web -t lib/main_public.dart --dart-define=API_BASE_URL=https://your-api.example.com

# Admin panel
flutter build web -t lib/main_admin.dart --dart-define=ADMIN_APP=true --dart-define=API_BASE_URL=https://your-api.example.com
```

## Docker (PostgreSQL)

```bash
docker compose up --build
```

Set `DATABASE_URL=postgresql://portfolio:portfolio@localhost:5432/portfolio` in `backend/.env`.

## Testing

```bash
# Backend
cd backend && PYTHONPATH=. pytest tests/ -q

# Flutter
cd apps/portfolio && flutter test && flutter analyze
```

## Replacing Placeholder Content

1. Log in to the admin panel
2. Edit Profile, Services, Qualifications, etc.
3. Use **Preview** to see draft changes (generates preview token)
4. Click **Publish All** to make changes live on the public site
5. Turn off demo banner in Site Settings when ready

## Reset Demo Data

```python
from app.core.database import SessionLocal, init_db
from app.cli.seed import clear_demo_content, seed_demo_content
init_db()
db = SessionLocal()
clear_demo_content(db)
seed_demo_content(db)
```

## Important Notes

- **NOT deployed** — local development only unless you configure deployment
- **No paid services activated**
- All content is CMS-driven — no source code changes needed for content updates
- Placeholder content is clearly marked DEMO / PLACEHOLDER
