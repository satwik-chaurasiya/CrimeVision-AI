"""
Unit tests for individual CrimeVision AI forensic service modules.
"""
import os
import sys
from pathlib import Path

import cv2
import numpy as np

BACKEND_DIR = Path(__file__).resolve().parent.parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

os.environ["CRIMEVISION_MODEL_MODE"] = "lightweight"

from services.vision_service import VisionService
from audio_module.audio_service import AudioService
from video_module.video_service import VideoService
from services.fusion_service import FusionService


def test_vision_service_image_hypotheses_and_3d_layout(tmp_path):
    img_path = tmp_path / "crime_scene.jpg"
    img = np.full((360, 480, 3), 40, dtype=np.uint8)
    cv2.rectangle(img, (150, 70), (225, 310), (210, 195, 185), -1)
    cv2.rectangle(img, (250, 180), (330, 195), (220, 225, 230), -1)
    cv2.imwrite(str(img_path), img)

    svc = VisionService()
    res = svc.analyze_image(str(img_path))

    assert res["total_detections"] >= 1
    assert "Summary Type:" in res["refined_summary"]
    assert "Brief Description:" in res["refined_summary"]
    assert len(res["hypotheses"]) >= 1
    assert "entities" in res["scene_3d"]
    assert res["scene_3d"]["bounds"]["width"] == 12


def test_audio_service_entities_and_timeline():
    svc = AudioService()
    res = svc.analyze_transcript_text(
        "At 21:30 the suspect pulled a gun, threatened the cashier, and stole the register cash.",
        speaker="Cashier",
    )
    assert "gun" in res["forensic_entities"]["weapon_mentions"]
    assert "threatened" in res["forensic_entities"]["violence_actions"]
    assert "stole" in res["forensic_entities"]["property_actions"]
    assert len(res["timeline"]) >= 1
    assert res["timeline"][0]["event_type"] == "Weapon Reference"


def test_video_service_second_by_second_and_classification(tmp_path):
    vpath = tmp_path / "clip.mp4"
    fourcc = cv2.VideoWriter_fourcc(*"mp4v")
    writer = cv2.VideoWriter(str(vpath), fourcc, 10.0, (320, 240))
    for i in range(25):
        frame = np.full((240, 320, 3), 45, dtype=np.uint8)
        cv2.rectangle(frame, (30 + i * 7, 50), (85 + i * 7, 200), (200, 195, 190), -1)
        writer.write(frame)
    writer.release()

    svc = VideoService()
    res = svc.analyze_video(str(vpath))
    assert res["sampled_keyframes"] >= 2
    assert "crime_classification" in res
    assert res["crime_classification"]["crime_type"]
    assert res["events"][0]["timestamp_sec"] == 0.0


def test_fusion_service_3d_and_classification():
    fusion = FusionService()
    img_data = [{
        "filename": "cam1.jpg",
        "people_count": 2,
        "weapon_count": 1,
        "weapons_detected": ["knife"],
        "scene_classification": {"primary_scene": "Commercial Store / Counter"},
        "refined_summary": "Summary Type: Armed Robbery\nBrief Description: Suspect with knife.",
        "scene_3d": {
            "scene_environment": "Commercial Store / Counter",
            "entities": [{"id": "ent_1", "label": "knife", "category": "Weapon", "confidence": 0.85, "position": [1.0, 0.2, 0.5], "dimensions": [0.4, 0.3, 0.4]}],
        },
    }]
    aud_data = [{
        "filename": "911.wav",
        "forensic_entities": {
            "weapon_mentions": ["knife"],
            "violence_actions": ["threatened"],
            "property_actions": ["stole"],
            "distress_markers": ["help"],
            "urgency_score": 0.72,
        },
        "segments": [{"start": 1.0, "timestamp_formatted": "00:01.00", "text": "He stole the cash with a knife."}],
    }]

    out = fusion.fuse_case({"case_id": "UNIT-1", "title": "Unit Test Case"}, img_data, [], aud_data)
    assert out["classification"]["primary_classification"] == "Robbery"
    assert out["classification"]["severity"] in ("High", "Critical")
    assert out["classification"]["llm_reasoning"]
    assert len(out["scene_3d"]["entities"]) == 1
