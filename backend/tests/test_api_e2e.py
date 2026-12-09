"""
End-to-end tests for CrimeVision AI Flask API and Multimodal Forensic Services.
"""
import io
import os
import sys
import wave
import math
import struct
import tempfile
from pathlib import Path

import cv2
import numpy as np
import pytest

BACKEND_DIR = Path(__file__).resolve().parent.parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

os.environ["CRIMEVISION_MODEL_MODE"] = "lightweight"
os.environ["PRELOAD_MODELS"] = "false"

from app import create_app


@pytest.fixture
def client():
    import uuid
    os.environ["RATELIMIT_ENABLED"] = "false"
    app = create_app()
    app.config["TESTING"] = True
    with app.test_client() as c:
        email = f"e2e_{uuid.uuid4().hex[:8]}@crimevision.ai"
        reg = c.post("/api/auth/register", json={
            "name": "E2E Investigator",
            "email": email,
            "password": "StrongPassword!123",
        })
        assert reg.status_code == 201
        yield c


def _make_test_image_bytes() -> io.BytesIO:
    img = np.full((320, 400, 3), 45, dtype=np.uint8)
    cv2.rectangle(img, (120, 80), (190, 290), (210, 195, 185), -1)
    cv2.rectangle(img, (210, 160), (285, 174), (220, 225, 230), -1)
    ok, buf = cv2.imencode(".jpg", img)
    assert ok
    return io.BytesIO(buf.tobytes())


def _make_test_wav_bytes() -> io.BytesIO:
    sr = 16000
    n_samples = int(sr * 1.5)
    bio = io.BytesIO()
    with wave.open(bio, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for i in range(n_samples):
            t = i / sr
            amp = 0.6 if 0.5 <= t <= 0.8 else 0.03
            val = int(amp * 32767 * math.sin(2 * math.pi * 440 * t))
            frames.extend(struct.pack("<h", val))
        wf.writeframes(bytes(frames))
    bio.seek(0)
    return bio


def _make_test_video_file(tmp_dir: Path) -> Path:
    vpath = tmp_dir / "sample.mp4"
    fourcc = cv2.VideoWriter_fourcc(*"mp4v")
    writer = cv2.VideoWriter(str(vpath), fourcc, 10.0, (320, 240))
    for i in range(15):
        frame = np.full((240, 320, 3), 35, dtype=np.uint8)
        cv2.rectangle(frame, (40 + i * 8, 60), (95 + i * 8, 200), (200, 200, 210), -1)
        writer.write(frame)
    writer.release()
    return vpath


def test_health_and_index(client):
    r_index = client.get("/")
    assert r_index.status_code == 200
    assert "CrimeVision AI" in r_index.get_json()["service"]

    r_health = client.get("/api/health")
    assert r_health.status_code == 200
    assert r_health.get_json()["status"] == "healthy"


def test_full_multimodal_pipeline_chat_and_pdf(client, tmp_path):
    # 1. Create case
    res = client.post("/api/upload/cases", json={"title": "Test Store Robbery", "description": "Pytest case"})
    assert res.status_code == 201
    case_id = res.get_json()["case"]["case_id"]

    try:
        # 2. Upload image, audio, video
        vid_path = _make_test_video_file(tmp_path)
        with open(vid_path, "rb") as vf:
            up_res = client.post(
                "/api/upload/evidence",
                data={
                    "case_id": case_id,
                    "files": [
                        (_make_test_image_bytes(), "scene.jpg"),
                        (_make_test_wav_bytes(), "witness.wav"),
                        (vf, "cctv.mp4"),
                    ],
                },
                content_type="multipart/form-data",
            )
        assert up_res.status_code == 201
        assert len(up_res.get_json()["uploaded"]) == 3

        # 3. Process full case + witness note
        proc_res = client.post(
            f"/api/process/case/{case_id}",
            json={"witness_transcript": "Suspect entered holding a knife and threatened the clerk before fleeing."},
        )
        assert proc_res.status_code == 200
        bundle = proc_res.get_json()["bundle"]

        assert len(bundle["image_analyses"]) == 1
        assert len(bundle["image_analyses"][0]["hypotheses"]) >= 1
        assert len(bundle["video_analyses"]) == 1
        assert "crime_classification" in bundle["video_analyses"][0]
        assert len(bundle["audio_analyses"]) >= 2
        assert "timeline" in bundle["audio_analyses"][0]

        fusion = bundle["fusion"]
        assert fusion["classification"]["primary_classification"]
        assert fusion["classification"]["llm_reasoning"]
        assert "scene_3d" in fusion
        assert len(fusion["timeline"]) >= 3
        assert len(fusion["hypotheses"]) >= 2

        # 4. Annotated WebP media serving check
        ann_url = bundle["image_analyses"][0]["annotated_image_url"]
        assert ann_url and ann_url.endswith(".webp")
        media_res = client.get(ann_url)
        assert media_res.status_code == 200
        assert len(media_res.data) > 200

        # 5. Persistent forensic chat check
        chat1 = client.post(f"/api/chat/{case_id}", json={"message": "Were any weapons detected or mentioned?"})
        assert chat1.status_code == 200
        assert "knife" in chat1.get_json()["reply"]["content"].lower() or "weapon" in chat1.get_json()["reply"]["content"].lower()

        hist_res = client.get(f"/api/chat/{case_id}")
        assert hist_res.status_code == 200
        assert len(hist_res.get_json()["history"]) == 2

        # 6. PDF report generation check
        pdf_res = client.get(f"/api/results/{case_id}/report/pdf")
        assert pdf_res.status_code == 200
        assert pdf_res.data.startswith(b"%PDF-")
    finally:
        client.delete(f"/api/upload/cases/{case_id}")


def test_demo_case_creation_and_processing(client):
    demo_res = client.post("/api/upload/demo")
    assert demo_res.status_code == 201
    case_id = demo_res.get_json()["case"]["case_id"]
    try:
        proc = client.post(f"/api/process/case/{case_id}", json={})
        assert proc.status_code == 200
        bundle = proc.get_json()["bundle"]
        assert bundle["case"]["status"] == "analyzed"
        assert len(bundle["fusion"]["timeline"]) >= 3
    finally:
        client.delete(f"/api/upload/cases/{case_id}")


def test_render_spa_serving_mode(monkeypatch):
    from config import API_CONFIG
    dist_dir = Path(API_CONFIG["frontend_dist_dir"])
    if not dist_dir.is_dir():
        pytest.skip("frontend/dist not built")

    monkeypatch.setitem(API_CONFIG, "serve_frontend", True)
    spa_app = create_app()
    spa_app.config["TESTING"] = True
    with spa_app.test_client() as spa_client:
        r_root = spa_client.get("/")
        assert r_root.status_code == 200
        assert b"CrimeVision AI" in r_root.data
        assert b'rel="canonical"' in r_root.data
        assert b'name="description"' in r_root.data
        assert b'property="og:image"' in r_root.data
        assert b"application/ld+json" in r_root.data
        assert b"<h1" in r_root.data

        r_privacy = spa_client.get("/privacy")
        assert r_privacy.status_code == 200
        assert b"Privacy Policy" in r_privacy.data

        # Custom 404 status (no soft-404)
        r_404 = spa_client.get("/nonexistent-route-xyz")
        assert r_404.status_code == 404
        assert b"noindex" in r_404.data

        # 301 Redirects
        r_redir = spa_client.get("/privacy-policy")
        assert r_redir.status_code == 301
        assert r_redir.headers["Location"].endswith("/privacy")

        # robots.txt & sitemap.xml
        r_robots = spa_client.get("/robots.txt")
        assert r_robots.status_code == 200
        assert "text/plain" in r_robots.content_type
        assert b"Sitemap:" in r_robots.data

        r_map = spa_client.get("/sitemap.xml")
        assert r_map.status_code == 200
        assert "xml" in r_map.content_type
        assert b"<urlset" in r_map.data

        r_api = spa_client.get("/api")
        assert r_api.status_code == 200
        assert "CrimeVision AI" in r_api.get_json()["service"]
        r_health = spa_client.get("/api/health")
        assert r_health.status_code == 200
        assert r_health.get_json()["status"] == "healthy"


def test_contact_form_endpoint(client, monkeypatch):
    from config import SECURITY_CONFIG
    monkeypatch.setitem(SECURITY_CONFIG, "admin_api_key", "test-admin-secret-xyz")

    bad = client.post("/api/contact", json={"name": "A", "email": "bad", "message": "short"})
    assert bad.status_code == 400

    ok = client.post(
        "/api/contact",
        json={
            "name": "Forensic Tester",
            "email": "tester@crimevision.ai",
            "subject": "Pre-launch Audit",
            "message": "Testing contact form submission and SQLite persistence.",
        },
    )
    assert ok.status_code == 201
    assert ok.get_json()["status"] == "received"

    # Non-admin investigator cannot list PII contact submissions
    forbidden = client.get("/api/contact")
    assert forbidden.status_code == 403

    listing = client.get("/api/contact", headers={"X-Admin-Token": "test-admin-secret-xyz"})
    assert listing.status_code == 200
    assert listing.get_json()["count"] >= 1
