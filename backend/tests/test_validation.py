"""
Unittest validation suite for CrimeVision AI fusion consistency,
session persistence, multilingual audio facts, time-based chat lookup, and API health.
Run with: python -m unittest backend/tests/test_validation.py
"""
import os
import sys
import tempfile
import unittest
from pathlib import Path

BACKEND_DIR = Path(__file__).resolve().parent.parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

os.environ["CRIMEVISION_MODEL_MODE"] = "lightweight"
os.environ["PRELOAD_MODELS"] = "false"

from app import create_app
from services.fusion_service import FusionService
from services.session_store import SessionStore
from services.chat_service import parse_time_from_question, get_event_at_time
from audio_module.audio_service import AudioService


class TestCrimeVisionValidation(unittest.TestCase):
    def setUp(self):
        self.flask_app = create_app()
        self.flask_app.config["TESTING"] = True
        self.app = self.flask_app.test_client()
        self.fusion_service = FusionService()

    def test_fusion_logic_consistency(self):
        audio_mock = [{"facts": {"locations": ["kitchen"]}}]
        text_mock = [{"entities": {"locations": ["kitchen"]}}]
        consistency = self.fusion_service._check_consistency([], audio_mock, text_mock)
        match_found = any(m["type"] == "location" and "kitchen" in m["values"] for m in consistency["matches"])
        self.assertTrue(match_found)
        self.assertGreater(consistency["overall_score"], 0.5)

    def test_api_health(self):
        response = self.app.get("/api/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["status"], "healthy")

    def test_time_based_chat_parsing(self):
        self.assertEqual(parse_time_from_question("What happened at 00:05?"), 5.0)
        self.assertEqual(parse_time_from_question("Who appeared at 12s?"), 12.0)
        tl = [
            {"timestamp_sec": 0.0, "event_title": "Scene Baseline"},
            {"timestamp_sec": 5.0, "event_title": "Subject Entry"},
        ]
        ev = get_event_at_time(tl, 5.0)
        self.assertIsNotNone(ev)
        self.assertEqual(ev["event_title"], "Subject Entry")

    def test_multilingual_audio_facts_and_translations(self):
        svc = AudioService()
        res = svc.analyze_transcript_text("A suspect entered the kitchen holding a knife at 22:10.")
        self.assertIn("English", res["translations"])
        self.assertIn("Hindi", res["translations"])
        self.assertIn("Telugu", res["translations"])
        self.assertIn("French", res["translations"])
        self.assertEqual(res["facts"]["where"], ["Kitchen"])

    def test_session_store_persistence(self):
        with tempfile.TemporaryDirectory() as tmp:
            store = SessionStore(sessions_dir=Path(tmp))
            sid = store.create_session({"timeline": [{"timestamp_sec": 1.0}]}, session_id="sess-test")
            reloaded = SessionStore(sessions_dir=Path(tmp))
            data = reloaded.get_session(sid)
            self.assertIsNotNone(data)
            self.assertEqual(data["timeline"][0]["timestamp_sec"], 1.0)


if __name__ == "__main__":
    unittest.main()
