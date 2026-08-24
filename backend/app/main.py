from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

from app.api.admin.routes import router as admin_router
from app.api.public.routes import router as public_router
from app.core.config import get_settings
from app.core.database import init_db
from app.services.auth_service import ensure_default_admin
from app.core.database import SessionLocal
from app.cli.seed import seed_demo_content
from app.cli.media_seed import ensure_demo_media, ensure_portrait_library, ensure_section_photos

settings = get_settings()


@asynccontextmanager
async def lifespan(_: FastAPI):
    Path("data").mkdir(exist_ok=True)
    Path(settings.media_root).mkdir(parents=True, exist_ok=True)
    init_db()
    db = SessionLocal()
    try:
        ensure_default_admin(db)
        if db.query(__import__("app.models", fromlist=["Profile"]).Profile).count() == 0:
            seed_demo_content(db)
        ensure_demo_media(db)
        ensure_portrait_library(db)
        ensure_section_photos(db)
    finally:
        db.close()
    yield


app = FastAPI(title=settings.app_name, lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_origin_regex=r"https://.*\.trycloudflare\.com",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(public_router, prefix=settings.api_prefix)
app.include_router(admin_router, prefix=settings.api_prefix)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get(settings.media_url_prefix + "/{filename}")
def serve_media(filename: str):
    path = Path(settings.media_root) / filename
    if not path.exists():
        from fastapi import HTTPException

        raise HTTPException(status_code=404, detail="Media not found")
    return FileResponse(path)


@app.get("/")
def root():
    landing = Path(__file__).resolve().parent / "static" / "landing.html"
    if landing.exists():
        return FileResponse(landing, media_type="text/html")
    return {"message": "Portfolio Platform API", "docs": "/docs", "public_page": "/api/public/page"}


def _mount_frontend_builds() -> None:
    repo_root = Path(__file__).resolve().parents[2]
    public_build = repo_root / "apps" / "portfolio" / "build" / "public"
    admin_build = repo_root / "apps" / "portfolio" / "build" / "admin"
    if public_build.exists():
        app.mount("/site", StaticFiles(directory=str(public_build), html=True), name="public-site")
    if admin_build.exists():
        app.mount("/admin-ui", StaticFiles(directory=str(admin_build), html=True), name="admin-site")


_mount_frontend_builds()
