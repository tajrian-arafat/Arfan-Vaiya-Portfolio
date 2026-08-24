import importlib
import sys

import pytest
from fastapi.testclient import TestClient


@pytest.fixture()
def client(tmp_path, monkeypatch):
    db_path = tmp_path / "test.db"
    media_path = tmp_path / "media"
    media_path.mkdir()
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_path}")
    monkeypatch.setenv("MEDIA_ROOT", str(media_path))

    for module_name in list(sys.modules.keys()):
        if module_name == "app" or module_name.startswith("app."):
            del sys.modules[module_name]

    from app.core.database import SessionLocal, init_db
    from app.cli.seed import seed_demo_content
    from app.main import app

    init_db()
    db = SessionLocal()
    seed_demo_content(db)
    db.close()

    with TestClient(app) as test_client:
        yield test_client


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_public_page(client):
    response = client.get("/api/public/page")
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["profile"]["display_name"] == "Dr. Arfanullah Raihan"
    assert data["profile"]["hero_image"]["url"]
    assert data["profile"]["profile_photo"]["url"]
    assert data["team_image"]["url"]
    service_titles = [s["title"] for s in data["services"]]
    assert "Cataract & Advanced Eye Surgery" in service_titles
    assert any(s["image"] and s["image"]["url"] for s in data["services"])
    assert len(data["sections"]) > 0
    assert data["demo_content_active"] is True
    assert len(data["locations"]) >= 2
    assert data["locations"][0]["consultation_days"]
    assert data["contact"]["review_url"]


def test_admin_login_and_update_flow(client):
    login = client.post("/api/admin/auth/login", json={"email": "admin@example.com", "password": "Admin123!"})
    assert login.status_code == 200
    token = login.json()["data"]["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    page = client.get("/api/admin/page", headers=headers)
    assert page.status_code == 200

    update = client.put(
        "/api/admin/profile",
        headers=headers,
        json={"headline": "Updated Headline"},
    )
    assert update.status_code == 200

    publish = client.post("/api/admin/publish", headers=headers)
    assert publish.status_code == 200

    public = client.get("/api/public/page")
    assert public.json()["data"]["profile"]["headline"] == "Updated Headline"


def test_admin_sections_list(client):
    login = client.post("/api/admin/auth/login", json={"email": "admin@example.com", "password": "Admin123!"})
    token = login.json()["data"]["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    response = client.get("/api/admin/sections", headers=headers)
    assert response.status_code == 200
    sections = response.json()["data"]
    assert len(sections) > 0
    assert "key" in sections[0]
    assert "_sa_instance_state" not in sections[0]


def test_media_library_includes_portraits(client):
    login = client.post("/api/admin/auth/login", json={"email": "admin@example.com", "password": "Admin123!"})
    token = login.json()["data"]["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    response = client.get("/api/admin/media", headers=headers)
    assert response.status_code == 200
    names = {item["original_name"] for item in response.json()["data"]}
    assert "Dr-Raihan-hero-portrait.jpg" in names
    assert "Dr-Raihan-about-portrait.jpg" in names
    assert "Dr-Raihan-in-clinic.jpg" in names
    assert "Dr-Raihan-slitlamp-exam.jpg" in names
    assert "Dr-Raihan-operating-theatre.jpg" in names
    assert "Dr-Raihan-clinical-rounds.jpg" in names
    assert "clinic-reception.jpg" in names


def test_contact_form(client):
    response = client.post(
        "/api/public/contact",
        json={
            "name": "Test User",
            "email": "test@example.com",
            "message": "This is a test inquiry message.",
        },
    )
    assert response.status_code == 200
    assert response.json()["data"]["success"] is True
