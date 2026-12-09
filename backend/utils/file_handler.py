"""
File handling and evidence validation utilities for CrimeVision AI.
"""
import os
import uuid
import shutil
from pathlib import Path
from typing import Optional, Tuple
from werkzeug.datastructures import FileStorage
from werkzeug.utils import secure_filename

from config import UPLOAD_DIR, PROCESSING_CONFIG, OUTPUT_DIR
from utils.logger import setup_logger

logger = setup_logger("file_handler")


def classify_media_type(filename: str) -> Optional[str]:
    """Classify uploaded filename into 'image', 'video', 'audio', or None."""
    ext = Path(filename).suffix.lower()
    if ext in PROCESSING_CONFIG["allowed_image_extensions"]:
        return "image"
    if ext in PROCESSING_CONFIG["allowed_video_extensions"]:
        return "video"
    if ext in PROCESSING_CONFIG["allowed_audio_extensions"]:
        return "audio"
    return None


def get_case_directories(case_id: str) -> Tuple[Path, Path]:
    """Return (upload_dir, output_dir) for a given case ID, creating them if needed."""
    safe_case_id = secure_filename(case_id) or str(uuid.uuid4())
    case_upload = UPLOAD_DIR / safe_case_id
    case_output = OUTPUT_DIR / safe_case_id
    case_upload.mkdir(parents=True, exist_ok=True)
    case_output.mkdir(parents=True, exist_ok=True)
    return case_upload, case_output


def _verify_file_signature(dest_path: Path, media_type: str) -> None:
    """Validate uploaded file contents match expected media headers (magic bytes / Pillow)."""
    if dest_path.stat().st_size == 0:
        raise ValueError("Uploaded file is empty")

    if media_type == "image":
        try:
            from PIL import Image
            with Image.open(dest_path) as im:
                im.verify()
        except Exception:
            raise ValueError("File content is not a valid image")
        return

    with open(dest_path, "rb") as f:
        header = f.read(32)

    if media_type == "audio":
        valid_audio = (
            header.startswith(b"RIFF")
            or header.startswith(b"ID3")
            or header.startswith(b"\xff\xfb")
            or header.startswith(b"\xff\xf3")
            or header.startswith(b"fLaC")
            or header.startswith(b"OggS")
            or b"ftyp" in header[:16]
        )
        if not valid_audio:
            raise ValueError("File signature does not match supported audio formats")
    elif media_type == "video":
        valid_video = (
            b"ftyp" in header[:16]
            or header.startswith(b"RIFF")
            or header.startswith(b"\x1a\x45\xdf\xa3")  # MKV / WebM EBML
        )
        if not valid_video:
            raise ValueError("File signature does not match supported video formats")


def save_uploaded_file(file_storage: FileStorage, case_id: str) -> dict:
    """Validate and save an uploaded evidence file into the case directory."""
    if not file_storage or not file_storage.filename:
        raise ValueError("No file provided")

    original_name = secure_filename(file_storage.filename)
    media_type = classify_media_type(original_name)
    if not media_type:
        raise ValueError(f"Unsupported file extension for '{original_name}'")

    case_upload, _ = get_case_directories(case_id)
    evidence_id = uuid.uuid4().hex[:12]
    stored_name = f"{evidence_id}_{original_name}"
    dest_path = case_upload / stored_name
    file_storage.save(str(dest_path))

    try:
        _verify_file_signature(dest_path, media_type)
    except ValueError:
        dest_path.unlink(missing_ok=True)
        raise

    size_bytes = dest_path.stat().st_size
    logger.info("Saved %s evidence '%s' (%d bytes) for case %s", media_type, stored_name, size_bytes, case_id)

    return {
        "evidence_id": evidence_id,
        "case_id": case_id,
        "original_filename": original_name,
        "stored_filename": stored_name,
        "media_type": media_type,
        "file_path": str(dest_path),
        "size_bytes": size_bytes,
    }


def copy_local_file_to_case(source_path: str, case_id: str) -> dict:
    """Copy a local sample/test file into a case's upload directory."""
    src = Path(source_path)
    if not src.exists():
        raise FileNotFoundError(f"Source file not found: {source_path}")

    media_type = classify_media_type(src.name)
    if not media_type:
        raise ValueError(f"Unsupported file extension: {src.suffix}")

    case_upload, _ = get_case_directories(case_id)
    evidence_id = uuid.uuid4().hex[:12]
    stored_name = f"{evidence_id}_{secure_filename(src.name)}"
    dest_path = case_upload / stored_name
    shutil.copy2(src, dest_path)

    return {
        "evidence_id": evidence_id,
        "case_id": case_id,
        "original_filename": src.name,
        "stored_filename": stored_name,
        "media_type": media_type,
        "file_path": str(dest_path),
        "size_bytes": dest_path.stat().st_size,
    }


def cleanup_temp_files(case_id: Optional[str] = None) -> int:
    """Remove temporary files, optionally scoped to a case."""
    from config import TEMP_DIR
    removed = 0
    target = TEMP_DIR / secure_filename(case_id) if case_id else TEMP_DIR
    if not target.exists():
        return 0
    for item in target.iterdir():
        if item.is_file():
            item.unlink(missing_ok=True)
            removed += 1
        elif item.is_dir():
            shutil.rmtree(item, ignore_errors=True)
            removed += 1
    return removed
