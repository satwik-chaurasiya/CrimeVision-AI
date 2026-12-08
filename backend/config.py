"""
Configuration module for CrimeVision AI - Intelligent Multimodal Forensic Analysis Platform.
"""
import os
from pathlib import Path
from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR.parent / ".env")
load_dotenv(BASE_DIR / ".env")

STORAGE_DIR = BASE_DIR / "storage"
UPLOAD_DIR = STORAGE_DIR / "uploads"
TEMP_DIR = STORAGE_DIR / "temp"
OUTPUT_DIR = STORAGE_DIR / "outputs"
REPORTS_DIR = STORAGE_DIR / "reports"
LOG_DIR = BASE_DIR / "logs"

for _directory in (STORAGE_DIR, UPLOAD_DIR, TEMP_DIR, OUTPUT_DIR, REPORTS_DIR, LOG_DIR):
    _directory.mkdir(parents=True, exist_ok=True)

API_CONFIG = {
    "host": os.getenv("API_HOST", "0.0.0.0"),
    "port": int(os.getenv("PORT", os.getenv("API_PORT", "5000"))),
    "debug": os.getenv("FLASK_DEBUG", "False").lower() in ("true", "1", "yes"),
    "serve_frontend": os.getenv("SERVE_FRONTEND", "false").lower() in ("true", "1", "yes"),
    "frontend_dist_dir": os.getenv(
        "FRONTEND_DIST_DIR",
        str((BASE_DIR.parent / "frontend" / "dist").resolve()),
    ),
    "max_content_length": 500 * 1024 * 1024,  # 500 MB
    "cors_origins": os.getenv("CORS_ORIGINS", "*").split(","),
}

MODEL_CONFIG = {
    "mode": os.getenv("CRIMEVISION_MODEL_MODE", "auto").lower(),
    "preload": os.getenv("PRELOAD_MODELS", "false").lower() in ("true", "1", "yes"),
    "rt_detr": {
        "model_id": os.getenv("RTDETR_MODEL_ID", "PekingU/rtdetr_r50vd"),
        "confidence_threshold": float(os.getenv("RTDETR_CONFIDENCE", "0.45")),
    },
    "clip": {
        "model_id": os.getenv("CLIP_MODEL_ID", "openai/clip-vit-base-patch32"),
        "scene_labels": [
            "Indoor Hallway",
            "Residential Living Room",
            "Bedroom",
            "Commercial Store / Counter",
            "Bank / Financial Lobby",
            "City Street / Road",
            "Alleyway",
            "Parking Lot / Garage",
            "Office / Workspace",
            "Warehouse / Storage Facility",
        ],
    },
    "blip2": {
        "backend": os.getenv("CAPTION_MODEL_BACKEND", "blip2").lower(),  # blip2 | blip | git | florence
        "model_id": os.getenv("BLIP2_MODEL_ID", "Salesforce/blip2-opt-2.7b"),
        "blip_model_id": os.getenv("BLIP_MODEL_ID", "Salesforce/blip-image-captioning-base"),
        "git_model_id": os.getenv("GIT_MODEL_ID", "microsoft/git-base"),
        "florence_model_id": os.getenv("FLORENCE_MODEL_ID", "microsoft/Florence-2-base"),
        "max_new_tokens": 64,
    },
    "sam": {
        "model_id": os.getenv("SAM_MODEL_ID", "facebook/sam-vit-base"),
    },
    "whisper": {
        "model_size": os.getenv("WHISPER_MODEL_SIZE", "base"),
    },
}

PROCESSING_CONFIG = {
    "allowed_image_extensions": {".jpg", ".jpeg", ".png", ".bmp", ".webp", ".tiff"},
    "allowed_video_extensions": {".mp4", ".avi", ".mov", ".mkv", ".webm"},
    "allowed_audio_extensions": {".wav", ".mp3", ".m4a", ".ogg", ".flac"},
    "video_sample_fps": float(os.getenv("VIDEO_SAMPLE_FPS", "1.0")),
    "max_video_frames": int(os.getenv("MAX_VIDEO_FRAMES", "24")),
    "nms_iou_threshold": 0.45,
    "weapon_labels": {
        "knife", "scissors", "gun", "pistol", "rifle", "firearm",
        "weapon", "bat", "baseball bat", "crowbar", "axe", "blade",
    },
    "person_labels": {"person", "human", "pedestrian", "suspect", "individual"},
    "vehicle_labels": {"car", "truck", "motorcycle", "bus", "van", "bicycle"},
}

GROQ_CONFIG = {
    "api_key": os.getenv("GROQ_API_KEY", ""),
    "groq_model": os.getenv("GROQ_MODEL", "llama-3.3-70b-versatile"),
    "temperature": 0.2,
    "max_tokens": 1024,
}

DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{(STORAGE_DIR / 'crimevision.db').as_posix()}")
