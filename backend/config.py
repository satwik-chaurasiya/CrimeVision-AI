"""
Configuration module for CrimeVision AI - Intelligent Multimodal Forensic Analysis Platform.
"""
import os
import secrets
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

_EPHEMERAL_DEV_SECRET = secrets.token_urlsafe(32)


def is_production_env() -> bool:
    return bool(os.getenv("RENDER")) or os.getenv("FLASK_ENV", "").lower() == "production"


def validate_production_env() -> None:
    """Ensure strong secrets and safe configuration are set in production."""
    if is_production_env():
        if os.getenv("FLASK_DEBUG", "False").lower() in ("true", "1", "yes"):
            raise RuntimeError("FLASK_DEBUG must be False in production.")
        for var in ("FLASK_SECRET_KEY", "JWT_SECRET_KEY"):
            val = os.getenv(var, "").strip()
            if not val or val.startswith("change-me"):
                raise RuntimeError(f"Production requires a strong {var} environment variable.")


SECURITY_CONFIG = {
    "flask_secret_key": os.getenv("FLASK_SECRET_KEY") or _EPHEMERAL_DEV_SECRET,
    "jwt_secret_key": os.getenv("JWT_SECRET_KEY") or _EPHEMERAL_DEV_SECRET,
    "jwt_exp_hours": int(os.getenv("JWT_EXP_HOURS", "24")),
    "admin_api_key": os.getenv("ADMIN_API_KEY", "").strip(),
    "internal_service_token": os.getenv(
        "INTERNAL_SERVICE_TOKEN",
        "" if is_production_env() else "dev-crimevision-internal-token",
    ).strip(),
    "cookie_secure": os.getenv("COOKIE_SECURE", "false").lower() in ("true", "1", "yes"),
    "session_encryption_key": os.getenv("SESSION_ENCRYPTION_KEY", "").strip(),
}

API_CONFIG = {
    "host": os.getenv("API_HOST", "0.0.0.0"),
    "port": int(os.getenv("PORT", os.getenv("API_PORT", "5000"))),
    "debug": False if is_production_env() else os.getenv("FLASK_DEBUG", "False").lower() in ("true", "1", "yes"),
    "serve_frontend": os.getenv("SERVE_FRONTEND", "false").lower() in ("true", "1", "yes"),
    "frontend_dist_dir": os.getenv(
        "FRONTEND_DIST_DIR",
        str((BASE_DIR.parent / "frontend" / "dist").resolve()),
    ),
    "max_content_length": int(os.getenv("MAX_UPLOAD_MB", "50")) * 1024 * 1024,  # 50 MB default
    "cors_origins": [
        o.strip()
        for o in os.getenv("CORS_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173").split(",")
        if o.strip()
    ],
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
