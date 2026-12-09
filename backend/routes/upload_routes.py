"""
Upload and Case Management Routes for CrimeVision AI.
"""
import wave
import struct
import math
import numpy as np
import cv2
from flask import Blueprint, request, jsonify, g
from pydantic import BaseModel, Field, ValidationError

from models.database import (
    create_case,
    list_cases,
    get_case,
    delete_case,
    add_evidence_record,
    list_evidence,
    save_audio_analysis,
)
from utils.auth import require_auth, require_case_owner, authorize_case_access
from utils.file_handler import save_uploaded_file, get_case_directories
from utils.logger import setup_logger
from audio_module.audio_service import AudioService

logger = setup_logger("upload_routes")
upload_bp = Blueprint("upload", __name__, url_prefix="/api/upload")
_audio_service = AudioService()


class CreateCasePayload(BaseModel):
    title: str = Field(default="Untitled Forensic Case", min_length=1, max_length=200)
    description: str = Field(default="", max_length=2000)


@upload_bp.route("/cases", methods=["GET"])
@require_auth
def get_cases_endpoint():
    """List forensic investigation cases owned by the authenticated user (or all for admin)."""
    is_admin = g.current_user.get("role") == "admin"
    return jsonify({"cases": list_cases(owner_id=g.current_user["sub"], include_all=is_admin)}), 200


@upload_bp.route("/cases", methods=["POST"])
@require_auth
def create_case_endpoint():
    """Create a new forensic investigation case owned by the authenticated user."""
    raw = request.get_json(silent=True) or {}
    if not (raw.get("title") or "").strip():
        raw = {**raw, "title": "Untitled Forensic Case"}
    try:
        data = CreateCasePayload.model_validate(raw)
    except ValidationError as exc:
        return jsonify({"error": "Invalid case payload", "details": exc.errors()}), 400

    case = create_case(
        title=data.title.strip(),
        description=data.description.strip(),
        owner_id=g.current_user["sub"],
    )
    return jsonify({"status": "created", "case": case}), 201


@upload_bp.route("/cases/<case_id>", methods=["DELETE"])
@require_case_owner
def delete_case_endpoint(case_id: str):
    """Delete a case and its evidence metadata (owner or admin only)."""
    deleted = delete_case(case_id)
    if not deleted:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    return jsonify({"status": "deleted", "case_id": case_id}), 200


@upload_bp.route("/evidence", methods=["POST"])
@require_auth
def upload_evidence_endpoint():
    """Upload one or more multimodal evidence files (image, video, audio) to an authorized case."""
    case_id = request.form.get("case_id")
    if not case_id:
        title = (request.form.get("title") or "Crime Scene Evidence Case")[:200]
        desc = (request.form.get("description") or "")[:2000]
        case = create_case(title=title, description=desc, owner_id=g.current_user["sub"])
        case_id = case["case_id"]
    else:
        err = authorize_case_access(case_id, g.current_user)
        if err is not None:
            return err

    files = request.files.getlist("files") or request.files.getlist("file")
    if not files:
        return jsonify({"error": "No evidence files provided under 'files' or 'file'"}), 400

    uploaded = []
    errors = []
    for f in files:
        try:
            meta = save_uploaded_file(f, case_id)
            record = add_evidence_record(case_id, meta)
            uploaded.append(record)
        except ValueError as exc:
            errors.append({"filename": f.filename, "error": str(exc)})

    if not uploaded and errors:
        return jsonify({"error": "All uploads failed", "details": errors}), 400

    return jsonify({
        "status": "uploaded",
        "case_id": case_id,
        "uploaded": uploaded,
        "errors": errors,
        "evidence": list_evidence(case_id),
    }), 201


@upload_bp.route("/demo", methods=["POST"])
@require_auth
def create_demo_case_endpoint():
    """Generate a ready-to-analyze synthetic multimodal crime scene case owned by caller."""
    case = create_case(
        title="Commercial Store Armed Incident (Demo)",
        description="Synthesized surveillance image, CCTV clip, and 911 witness statement for end-to-end multimodal reconstruction.",
        owner_id=g.current_user["sub"],
    )
    case_id = case["case_id"]
    case_upload, _ = get_case_directories(case_id)

    # 1. Generate synthetic crime scene image (640x480) with two human silhouettes + elongated metallic object
    img = np.full((480, 640, 3), 38, dtype=np.uint8)
    cv2.rectangle(img, (0, 340), (640, 480), (55, 55, 65), -1)  # floor
    cv2.rectangle(img, (40, 220), (220, 350), (85, 70, 55), -1)  # counter
    # Subject 1
    cv2.rectangle(img, (260, 150), (330, 360), (200, 180, 165), -1)
    cv2.circle(img, (295, 128), 22, (205, 185, 170), -1)
    # Subject 2
    cv2.rectangle(img, (430, 165), (500, 365), (170, 175, 195), -1)
    cv2.circle(img, (465, 142), 21, (185, 180, 175), -1)
    # Elongated metallic blade-like silhouette
    cv2.rectangle(img, (345, 215), (415, 229), (215, 220, 225), -1)

    img_path = case_upload / "demo_surveillance_frame.jpg"
    cv2.imwrite(str(img_path), img)
    add_evidence_record(case_id, {
        "evidence_id": "demoimg001",
        "original_filename": "surveillance_frame.jpg",
        "stored_filename": img_path.name,
        "media_type": "image",
        "file_path": str(img_path),
        "size_bytes": img_path.stat().st_size,
    })

    # 2. Generate synthetic 3-second CCTV clip showing subject movement
    vid_path = case_upload / "demo_cctv_clip.mp4"
    fourcc = cv2.VideoWriter_fourcc(*"mp4v")
    writer = cv2.VideoWriter(str(vid_path), fourcc, 10.0, (480, 360))
    for idx in range(30):
        frame = np.full((360, 480, 3), 42, dtype=np.uint8)
        cv2.rectangle(frame, (0, 260), (480, 360), (62, 62, 70), -1)
        shift = idx * 5
        cv2.rectangle(frame, (80 + shift, 120), (140 + shift, 280), (195, 190, 180), -1)
        cv2.circle(frame, (110 + shift, 100), 18, (200, 195, 185), -1)
        if idx >= 12:
            cv2.rectangle(frame, (145 + shift, 165), (205 + shift, 176), (220, 225, 230), -1)
        writer.write(frame)
    writer.release()

    add_evidence_record(case_id, {
        "evidence_id": "demovid001",
        "original_filename": "cctv_entrance_clip.mp4",
        "stored_filename": vid_path.name,
        "media_type": "video",
        "file_path": str(vid_path),
        "size_bytes": vid_path.stat().st_size,
    })

    # 3. Generate synthetic WAV audio + witness statement
    wav_path = case_upload / "demo_witness_audio.wav"
    sr = 16000
    dur = 3.0
    n_samples = int(sr * dur)
    with wave.open(str(wav_path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for i in range(n_samples):
            t = i / sr
            amp = 0.04
            if 0.8 <= t <= 1.2 or 1.9 <= t <= 2.3:
                amp = 0.65  # Simulated shout / impulse spike
            val = int(max(-32767, min(32767, amp * 32767 * math.sin(2 * math.pi * 440 * t))))
            frames.extend(struct.pack("<h", val))
        wf.writeframes(bytes(frames))

    add_evidence_record(case_id, {
        "evidence_id": "demoaud001",
        "original_filename": "witness_911_call.wav",
        "stored_filename": wav_path.name,
        "media_type": "audio",
        "file_path": str(wav_path),
        "size_bytes": wav_path.stat().st_size,
    })

    # Attach accompanying witness transcript context
    witness_res = _audio_service.analyze_transcript_text(
        "At 22:14 a suspect entered the store counter holding a knife and threatened the clerk. "
        "The clerk yelled for help, and the suspect grabbed cash and fled toward the street.",
        speaker="Store Clerk Witness",
        duration_sec=12.0,
    )
    save_audio_analysis(case_id, witness_res)

    return jsonify({
        "status": "created",
        "case": case,
        "evidence": list_evidence(case_id),
    }), 201
