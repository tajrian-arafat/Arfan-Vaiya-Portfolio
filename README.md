# Dr. Arfanullah Raihan — Portfolio Platform

CMS-driven public website and admin panel for a professional ophthalmology portfolio.

**Stack:** Flutter Web + FastAPI + SQLite (PostgreSQL optional)

## Architecture

See [docs/architecture/ARCHITECTURE.md](docs/architecture/ARCHITECTURE.md).

## What runs the system

```
apps/portfolio/     Flutter public site + admin CMS (web)
backend/            FastAPI API, auth, publish workflow, media
docs/architecture/  System architecture
scripts/            Build Flutter web apps for the API to serve
storage/media/      Uploaded images
docker-compose.yml  Optional PostgreSQL + API
```

Public site and admin are served from the API after a frontend build:

- Portfolio: `http://localhost:8000/site/`
- Admin: `http://localhost:8000/admin-ui/`
- API docs: `http://localhost:8000/docs`

Default admin login: `admin@example.com` / `Admin123!`

## Run locally

### 1. Backend

```bash
cd backend
pip install -r requirements.txt
mkdir -p data ../storage/media
cp .env.example .env
PYTHONPATH=. uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Demo content is seeded on first start.

### 2. Build and serve the websites

```bash
./scripts/build_frontend.sh
```

Then open `/site/` and `/admin-ui/` on the API port above.

Or run Flutter separately during development:

```bash
cd apps/portfolio
flutter pub get
flutter run -t lib/main_public.dart --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8080
flutter run -t lib/main_admin.dart --dart-define=ADMIN_APP=true --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8081
```

### 3. Optional PostgreSQL

```bash
docker compose up --build
```

Set `DATABASE_URL=postgresql://portfolio:portfolio@localhost:5432/portfolio` in `backend/.env`.

## Tests

```bash
cd backend && PYTHONPATH=. pytest tests/ -q
cd apps/portfolio && flutter test && flutter analyze
```
