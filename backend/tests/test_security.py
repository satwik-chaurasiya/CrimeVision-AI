"""
Security test suite verifying authentication, Argon2 hashing, IDOR isolation,
RBAC, rate limiting, security headers, CORS, dotfile blocking, upload signatures,
ReportLab escaping, and encrypted session storage.
"""
import io
import os
import sys
import uuid
from pathlib import Path

import pytest

BACKEND_DIR = Path(__file__).resolve().parent.parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

os.environ["CRIMEVISION_MODEL_MODE"] = "lightweight"
os.environ["PRELOAD_MODELS"] = "false"

from app import create_app
from config import SECURITY_CONFIG
from models.database import get_user_by_email
from services.session_store import SessionStore
from services.report_service import ReportService


def _register_user(app, email_prefix="sec"):
    c = app.test_client()
    email = f"{email_prefix}_{uuid.uuid4().hex[:8]}@crimevision.ai"
    res = c.post("/api/auth/register", json={
        "name": "Security User",
        "email": email,
        "password": "StrongPassword!123",
        "role": "admin",  # Attempt privilege escalation; must be ignored
    })
    assert res.status_code == 201
    assert res.get_json()["user"]["role"] == "investigator"
    return c, email, res.get_json()["token"]


def test_unauthenticated_access_blocked():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    c = app.test_client()

    assert c.get("/api/upload/cases").status_code == 401
    assert c.post("/api/upload/cases", json={"title": "Unauth"}).status_code == 401
    assert c.post("/api/upload/demo").status_code == 401
    assert c.get("/api/results/CASE-NONE").status_code == 401
    assert c.post("/api/chat/CASE-NONE", json={"message": "hi"}).status_code == 401
    assert c.get("/api/contact").status_code == 401


def test_argon2_hashing_and_login():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    c, email, _ = _register_user(app, "argon")

    stored = get_user_by_email(email)
    assert stored["password_hash"].startswith("$argon2")

    c.post("/api/auth/logout")
    assert c.get("/api/auth/me").status_code == 401

    bad = c.post("/api/auth/login", json={"email": email, "password": "WrongPassword"})
    assert bad.status_code == 401

    ok = c.post("/api/auth/login", json={"email": email, "password": "StrongPassword!123"})
    assert ok.status_code == 200
    assert c.get("/api/auth/me").status_code == 200


def test_idor_cross_user_isolation():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    client_a, _, _ = _register_user(app, "usera")
    client_b, _, _ = _register_user(app, "userb")

    create_res = client_a.post("/api/upload/cases", json={"title": "Confidential Case A"})
    assert create_res.status_code == 201
    case_id = create_res.get_json()["case"]["case_id"]

    try:
        # User B cannot list, read, process, chat, or delete User A's case
        b_cases = client_b.get("/api/upload/cases").get_json()["cases"]
        assert all(c["case_id"] != case_id for c in b_cases)
        assert client_b.get(f"/api/results/{case_id}").status_code == 403
        assert client_b.post(f"/api/process/case/{case_id}", json={}).status_code == 403
        assert client_b.post(f"/api/chat/{case_id}", json={"message": "leak"}).status_code == 403
        assert client_b.delete(f"/api/upload/cases/{case_id}").status_code == 403
    finally:
        client_a.delete(f"/api/upload/cases/{case_id}")


def test_security_headers_cors_and_dotfile_blocking():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    c = app.test_client()

    r = c.get("/api/health", headers={"Origin": "https://evil.example.com"})
    assert r.status_code == 200
    assert r.headers.get("X-Frame-Options") == "DENY"
    assert r.headers.get("X-Content-Type-Options") == "nosniff"
    assert "Content-Security-Policy" in r.headers
    assert "Referrer-Policy" in r.headers
    assert r.headers.get("Access-Control-Allow-Origin") != "*"
    assert r.headers.get("Access-Control-Allow-Origin") != "https://evil.example.com"

    assert c.get("/.env").status_code == 404
    assert c.get("/.git/config").status_code == 404
    assert c.get("/app.py").status_code == 404
    assert c.get("/storage/crimevision.db").status_code == 404


def test_upload_magic_byte_validation():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    c, _, _ = _register_user(app, "upload")
    case_id = c.post("/api/upload/cases", json={"title": "Upload Check"}).get_json()["case"]["case_id"]

    try:
        fake_img = io.BytesIO(b"<html>not actually a jpeg</html>")
        res = c.post(
            "/api/upload/evidence",
            data={"case_id": case_id, "files": (fake_img, "spoof.jpg")},
            content_type="multipart/form-data",
        )
        assert res.status_code == 400
    finally:
        c.delete(f"/api/upload/cases/{case_id}")


def test_reportlab_markup_injection_escaped():
    svc = ReportService()
    bundle = {
        "case": {
            "case_id": "SEC-PDF-1",
            "title": "<script>alert(1)</script> & <b>unclosed tag",
        },
        "fusion": {
            "executive_summary": "Summary with <malformed> & characters",
            "classification": {"primary_classification": "Robbery", "severity": "High", "confidence": 0.8},
            "timeline": [{"timestamp_formatted": "00:01", "modality": "audio", "event_title": "<img src=x>", "details": "Test & <detail>"}],
            "hypotheses": [{"title": "<H1>", "likelihood": "High", "narrative": "A & B < C"}],
        },
        "image_analyses": [],
        "video_analyses": [],
        "audio_analyses": [],
    }
    pdf_path = svc.generate_pdf_report(bundle)
    assert pdf_path.exists()
    assert pdf_path.read_bytes().startswith(b"%PDF-")


def test_session_store_encrypted_at_rest(tmp_path):
    store = SessionStore(sessions_dir=tmp_path)
    secret_marker = "CONFIDENTIAL_WITNESS_MARKER_9911"
    sid = store.create_session({"secret": secret_marker}, session_id="enc-case")
    enc_file = tmp_path / "session_enc-case.enc"
    assert enc_file.is_file()
    assert secret_marker.encode("utf-8") not in enc_file.read_bytes()
    assert store.get_session(sid)["secret"] == secret_marker


def test_rate_limiting_enforced(monkeypatch):
    monkeypatch.setenv("RATELIMIT_ENABLED", "true")
    monkeypatch.setenv("RATE_LIMIT_CONTACT", "2 per minute")
    app = create_app()
    app.config["TESTING"] = True
    c = app.test_client()

    payload = {
        "name": "Rate Tester",
        "email": "rate@crimevision.ai",
        "message": "Testing rate limiting enforcement on contact.",
    }
    assert c.post("/api/contact", json=payload).status_code == 201
    assert c.post("/api/contact", json=payload).status_code == 201
    assert c.post("/api/contact", json=payload).status_code == 429
