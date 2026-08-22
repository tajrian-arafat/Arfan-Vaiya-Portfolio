from fastapi import APIRouter, Depends, Query, Request
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import is_valid_preview_token
from app.schemas.common import ApiResponse
from app.schemas.content import ContactFormRequest
from app.services.content_service import build_public_page
from app.models import ContactInquiry

router = APIRouter(prefix="/public", tags=["public"])


@router.get("/page")
def get_public_page(
    preview_token: str | None = Query(default=None),
    db: Session = Depends(get_db),
) -> ApiResponse[dict]:
    include_drafts = is_valid_preview_token(preview_token)
    return ApiResponse(data=build_public_page(db, include_drafts=include_drafts))


@router.get("/meta")
def get_seo_meta(
    preview_token: str | None = Query(default=None),
    db: Session = Depends(get_db),
) -> ApiResponse[dict]:
    page = build_public_page(db, include_drafts=is_valid_preview_token(preview_token))
    seo = page["seo"]
    profile = page["profile"]
    return ApiResponse(
        data={
            "title": seo["page_title"],
            "description": seo["meta_description"],
            "keywords": seo.get("keywords"),
            "canonical": seo.get("canonical_url"),
            "og_title": seo.get("og_title") or seo["page_title"],
            "og_description": seo.get("og_description") or seo["meta_description"],
            "og_image": (seo.get("og_image") or {}).get("url"),
            "json_ld": {
                "@context": "https://schema.org",
                "@type": seo.get("schema_type", "Person"),
                "name": profile.get("display_name"),
                "jobTitle": profile.get("professional_title"),
                "description": profile.get("short_bio"),
            },
        }
    )


@router.get("/sitemap.xml")
def sitemap(db: Session = Depends(get_db)) -> str:
    page = build_public_page(db)
    base = page["seo"].get("canonical_url") or "http://localhost:8080"
    return f"""<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">
  <url><loc>{base}/</loc></url>
</urlset>"""


@router.get("/robots.txt")
def robots(db: Session = Depends(get_db)) -> str:
    page = build_public_page(db)
    base = page["seo"].get("canonical_url") or "http://localhost:8080"
    return f"User-agent: *\nAllow: /\nSitemap: {base}/api/public/sitemap.xml\n"


@router.post("/contact")
def submit_contact(
    payload: ContactFormRequest,
    request: Request,
    db: Session = Depends(get_db),
) -> ApiResponse[dict]:
    inquiry = ContactInquiry(
        name=payload.name,
        email=payload.email,
        phone=payload.phone,
        message=payload.message,
        ip_address=request.client.host if request.client else None,
    )
    db.add(inquiry)
    db.commit()
    # Mock email notification in development
    return ApiResponse(data={"success": True, "message": "Thank you for your message. We will respond soon."})
