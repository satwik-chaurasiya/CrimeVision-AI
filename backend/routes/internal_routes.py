"""
Internal AI Worker Bridge Routes for Serverpod Mobile Backend.
Stateless compute endpoints authenticated via X-Service-Token.
"""
import base64
import uuid
from pathlib import Path
from typing import Any, Dict

from flask import Blueprint, abort, jsonify, request, send_file
from werkzeug.utils import secure_filename

from audio_module.audio_service import AudioService
from config import OUTPUT_DIR
from services.chat_service import ChatService
from services.fusion_service import FusionService
from services.report_service import ReportService
from services.vision_service import VisionService
from utils.auth import require_internal_service
from utils.demo_generator import DEMO_WITNESS_TRANSCRIPT, generate_demo_media_files
from utils.file_handler import save_uploaded_file
from utils.logger import setup_logger
from video_module.video_service import VideoService

logger = setup_logger("internal_routes")
internal_bp = Blueprint("internal", __name__, url_prefix="/api/internal")

_vision_service = VisionService()
_audio_service = AudioService()
_video_service = VideoService(vision_service=_vision_service)
_fusion_service = FusionService()
_chat_service = ChatService()
_report_service = ReportService()


@internal_bp.route("/health", methods=["GET"])
@require_internal_service
def internal_health():
    """Verify internal AI worker readiness and service-token auth."""
    return jsonify({"status": "ready", "worker": "crimevision-python-ai"}), 200


@internal_bp.route("/demo", methods=["POST"])
@require_internal_service
def internal_generate_demo():
    """Synthesize demo image, video, audio files (base64) and witness transcript analysis."""
    payload = request.get_json(silent=True) or {}
    case_id = secure_filename(str(payload.get("case_id", ""))) or f"CASE-{uuid.uuid4().hex[:8].upper()}"

    media_meta = generate_demo_media_files(case_id)
    media_items = []
    for item in media_meta:
        raw_bytes = Path(item["file_path"]).read_bytes()
        media_items.append({
            "evidence_id": item["evidence_id"],
            "original_filename": item["original_filename"],
            "stored_filename": item["stored_filename"],
            "media_type": item["media_type"],
            "size_bytes": item["size_bytes"],
            "content_base64": base64.b64encode(raw_bytes).decode("ascii"),
        })

    witness_analysis = _audio_service.analyze_transcript_text(
        DEMO_WITNESS_TRANSCRIPT,
        speaker="Store Clerk Witness",
        duration_sec=12.0,
    )
    return jsonify({
        "case_id": case_id,
        "media_items": media_items,
        "witness_analysis": witness_analysis,
    }), 200


@internal_bp.route("/analyze/evidence", methods=["POST"])
@require_internal_service
def internal_analyze_evidence():
    """Analyze either an uploaded evidence file or a typed witness transcript."""
    if request.is_json:
        payload = request.get_json(silent=True) or {}
        transcript = str(payload.get("witness_transcript", "")).strip()
        if not transcript:
            return jsonify({"error": "witness_transcript is required for JSON analysis"}), 400
        speaker = str(payload.get("speaker", "Investigator Note / Witness"))[:120]
        analysis = _audio_service.analyze_transcript_text(transcript, speaker=speaker)
        return jsonify({"status": "success", "media_type": "audio", "analysis": analysis}), 200

    case_id = secure_filename(str(request.form.get("case_id", ""))) or f"CASE-{uuid.uuid4().hex[:8].upper()}"
    evidence_id = secure_filename(str(request.form.get("evidence_id", ""))) or uuid.uuid4().hex[:12]

    if "file" not in request.files:
        return jsonify({"error": "Missing 'file' part in multipart payload"}), 400

    try:
        saved = save_uploaded_file(request.files["file"], case_id)
    except ValueError as exc:
        return jsonify({"error": str(exc)}), 400

    mtype = saved["media_type"]
    fpath = saved["file_path"]
    if mtype == "image":
        analysis = _vision_service.analyze_image(fpath, case_id=case_id, evidence_id=evidence_id)
    elif mtype == "video":
        analysis = _video_service.analyze_video(fpath, case_id=case_id, evidence_id=evidence_id)
    elif mtype == "audio":
        analysis = _audio_service.analyze_audio(fpath, evidence_id=evidence_id)
    else:
        return jsonify({"error": f"Unsupported media type '{mtype}'"}), 400

    return jsonify({"status": "success", "media_type": mtype, "analysis": analysis}), 200


@internal_bp.route("/fuse", methods=["POST"])
@require_internal_service
def internal_fuse_case():
    """Run multimodal fusion across pre-analyzed image, video, and audio JSON payloads."""
    payload: Dict[str, Any] = request.get_json(silent=True) or {}
    case_meta = payload.get("case") or {}
    image_analyses = payload.get("image_analyses") or []
    video_analyses = payload.get("video_analyses") or []
    audio_analyses = payload.get("audio_analyses") or []

    fusion = _fusion_service.fuse_case(case_meta, image_analyses, video_analyses, audio_analyses)
    return jsonify({"status": "fused", "fusion": fusion}), 200


@internal_bp.route("/chat", methods=["POST"])
@require_internal_service
def internal_chat():
    """Run grounded forensic Q&A using a case bundle supplied by Serverpod."""
    payload: Dict[str, Any] = request.get_json(silent=True) or {}
    bundle = payload.get("bundle")
    message = str(payload.get("message", "")).strip()
    mode = str(payload.get("mode", "all")).strip() or "all"
    history = payload.get("history") or []

    if not isinstance(bundle, dict) or "case" not in bundle:
        return jsonify({"error": "Valid case bundle is required"}), 400
    if not message:
        return jsonify({"error": "Message text is required"}), 400

    answer, citations = _chat_service.answer_from_bundle(bundle, message, history, mode=mode)
    return jsonify({"content": answer, "citations": citations}), 200


@internal_bp.route("/report/pdf", methods=["POST"])
@require_internal_service
def internal_pdf_report():
    """Render a forensic PDF intelligence report from a Serverpod-supplied case bundle."""
    bundle = request.get_json(silent=True) or {}
    if not isinstance(bundle, dict) or "case" not in bundle:
        return jsonify({"error": "Valid case bundle is required"}), 400

    pdf_path = _report_service.generate_pdf_report(bundle)
    return send_file(
        str(pdf_path),
        mimetype="application/pdf",
        as_attachment=True,
        download_name=pdf_path.name,
    )


@internal_bp.route("/media/<case_id>/<subdir>/<filename>", methods=["GET"])
@require_internal_service
def internal_serve_media(case_id: str, subdir: str, filename: str):
    """Stream generated annotated images or video keyframes safely to Serverpod."""
    if subdir not in ("annotated", "keyframes"):
        abort(404)
    safe_case = secure_filename(case_id)
    safe_name = secure_filename(filename)
    if not safe_case or not safe_name or safe_name.startswith("."):
        abort(404)
    base_dir = (OUTPUT_DIR / safe_case / subdir).resolve()
    target = (base_dir / safe_name).resolve()
    if not target.is_relative_to(base_dir) or not target.is_file():
        abort(404)
    return send_file(str(target))
