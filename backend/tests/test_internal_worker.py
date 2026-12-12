"""
Integration tests for the internal Serverpod-to-Python AI worker bridge routes.
"""
import base64
import io
import os
import sys
from pathlib import Path

BACKEND_DIR = Path(__file__).resolve().parent.parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

os.environ["CRIMEVISION_MODEL_MODE"] = "lightweight"
os.environ["PRELOAD_MODELS"] = "false"

from app import create_app
from config import SECURITY_CONFIG


def _headers():
    return {"X-Service-Token": SECURITY_CONFIG["internal_service_token"]}


def test_internal_routes_reject_missing_or_wrong_token():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    c = app.test_client()

    assert c.get("/api/internal/health").status_code == 401
    assert c.get("/api/internal/health", headers={"X-Service-Token": "wrong"}).status_code == 401
    assert c.post("/api/internal/demo", json={}).status_code == 401
    assert c.post("/api/internal/fuse", json={}).status_code == 401


def test_internal_demo_analyze_fuse_chat_pdf_pipeline():
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    c = app.test_client()
    hdrs = _headers()

    assert c.get("/api/internal/health", headers=hdrs).status_code == 200

    # 1. Generate synthetic demo payload
    demo_res = c.post("/api/internal/demo", json={"case_id": "CASE-INT-DEMO"}, headers=hdrs)
    assert demo_res.status_code == 200
    demo = demo_res.get_json()
    assert len(demo["media_items"]) == 3
    assert demo["witness_analysis"]["transcript"]

    # 2. Analyze the image item via multipart upload
    img_item = next(m for m in demo["media_items"] if m["media_type"] == "image")
    img_bytes = base64.b64decode(img_item["content_base64"])
    ana_res = c.post(
        "/api/internal/analyze/evidence",
        data={
            "case_id": "CASE-INT-DEMO",
            "evidence_id": img_item["evidence_id"],
            "file": (io.BytesIO(img_bytes), img_item["original_filename"]),
        },
        headers=hdrs,
        content_type="multipart/form-data",
    )
    assert ana_res.status_code == 200
    img_analysis = ana_res.get_json()["analysis"]
    assert img_analysis["people_count"] >= 1

    # 3. Fuse results
    fuse_res = c.post(
        "/api/internal/fuse",
        json={
            "case": {"case_id": "CASE-INT-DEMO", "title": "Internal Bridge Test"},
            "image_analyses": [img_analysis],
            "video_analyses": [],
            "audio_analyses": [demo["witness_analysis"]],
        },
        headers=hdrs,
    )
    assert fuse_res.status_code == 200
    fusion = fuse_res.get_json()["fusion"]
    assert fusion["classification"]["primary_classification"]
    assert len(fusion["timeline"]) >= 2

    # 4. Grounded chat
    bundle = {
        "case": {"case_id": "CASE-INT-DEMO", "title": "Internal Bridge Test"},
        "image_analyses": [img_analysis],
        "video_analyses": [],
        "audio_analyses": [demo["witness_analysis"]],
        "fusion": fusion,
    }
    chat_res = c.post(
        "/api/internal/chat",
        json={"bundle": bundle, "message": "Were any weapons mentioned?", "mode": "all", "history": []},
        headers=hdrs,
    )
    assert chat_res.status_code == 200
    assert "knife" in chat_res.get_json()["content"].lower()

    # 5. PDF export
    pdf_res = c.post("/api/internal/report/pdf", json=bundle, headers=hdrs)
    assert pdf_res.status_code == 200
    assert pdf_res.data.startswith(b"%PDF")
