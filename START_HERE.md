# START HERE — View the Portfolio Website

You cloned a **deployment-ready** system with three parts. Only one of them is the visual website.

---

## What you saw (Swagger) is NOT the website

| URL | What it is |
|-----|------------|
| http://localhost:8000/docs | **API documentation** (Swagger) — developer tool |
| http://localhost:8000/api/public/page | Raw JSON data — not a designed page |

The **portfolio website** is the Flutter app (hero, about, services, testimonials, contact, etc.).

---

## Links to check the system

### A. Portfolio website (what visitors see)

**http://localhost:8080**

(Needs: backend running + Flutter app running — see below)

**Admin Login** button is in the top navigation bar on the public site (opens `/admin-ui/`).

### B. Admin CMS (edit content)

**http://localhost:8081**

Login: `admin@example.com` / `Admin123!`

### C. Backend only (what you have now)

| Link | Purpose |
|------|---------|
| http://localhost:8000/ | Start here page (explains links) |
| http://localhost:8000/health | Server OK? |
| http://localhost:8000/api/public/page | All portfolio content as JSON |
| http://localhost:8000/docs | Swagger (API reference) |

---

## Run the full system (Windows)

### Step 1 — Backend (Terminal 1) — you may already have this

```powershell
cd backend
pip install -r requirements.txt
mkdir data
mkdir ..\storage\media
copy .env.example .env
$env:PYTHONPATH="."
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

### Step 2 — Install Flutter (one time)

1. https://docs.flutter.dev/get-started/install/windows  
2. Extract to `C:\src\flutter`, add `C:\src\flutter\bin` to PATH  
3. New terminal: `flutter doctor` and `flutter config --enable-web`

### Step 3 — Portfolio website (Terminal 2)

```powershell
cd apps\portfolio
flutter pub get
flutter run -t lib/main_public.dart --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8080
```

Open **http://localhost:8080**

### Step 4 — Admin panel (Terminal 3)

```powershell
cd apps\portfolio
flutter run -t lib/main_admin.dart --dart-define=ADMIN_APP=true --dart-define=API_BASE_URL=http://localhost:8000 -d web-server --web-port 8081
```

Open **http://localhost:8081**

---

## Optional: build once, serve from port 8000

After Flutter is installed:

```powershell
.\scripts\build_frontend.ps1
```

Then only run the backend. Open:

- Portfolio: **http://localhost:8000/site/**
- Admin: **http://localhost:8000/admin-ui/**

---

## Architecture — what was built (top to bottom)

| Layer | Built? | How you view it |
|-------|--------|-----------------|
| Architecture docs | Yes | `docs/architecture/` |
| FastAPI backend + CMS API | Yes | http://localhost:8000/docs |
| SQLite database + demo seed | Yes | Auto on backend start |
| Auth (JWT) + admin login | Yes | Admin app or Swagger login |
| Public Flutter website (all sections) | Yes | **http://localhost:8080** |
| Admin Flutter CMS | Yes | **http://localhost:8081** |
| Media upload | Yes | Admin app |
| Preview + publish | Yes | Admin app |
| SEO endpoints | Yes | `/api/public/meta`, sitemap |
| Tests + CI | Yes | `pytest`, `flutter test` |
| Docker Compose | Yes | `docker compose up` |
| Production deploy | Ready, **not deployed** | See `docs/SETUP.md` |

### Public website sections (all implemented)

Hero, contact strip, about, statistics, services, qualifications, experience, testimonials, videos, locations, CTA banner, contact form, footer, navigation, demo banner.

---

## Quick test without Flutter

Backend only proves the **engine** works, not the **design**:

1. http://localhost:8000/api/public/page → JSON with `Dr. Example Name`  
2. Install Flutter → http://localhost:8080 → full visual site  

**Deployment-ready** means the code can be deployed later; it does not mean opening `/docs` shows the portfolio design.
