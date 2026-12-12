"""
Upload and Case Management Routes for CrimeVision AI.
"""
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
from utils.demo_generator import generate_demo_media_files, DEMO_WITNESS_TRANSCRIPT
from utils.file_handler import save_uploaded_file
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
    for meta in generate_demo_media_files(case_id):
        add_evidence_record(case_id, meta)

    # Attach accompanying witness transcript context
    witness_res = _audio_service.analyze_transcript_text(
        DEMO_WITNESS_TRANSCRIPT,
        speaker="Store Clerk Witness",
        duration_sec=12.0,
    )
    save_audio_analysis(case_id, witness_res)

    return jsonify({
        "status": "created",
        "case": case,
        "evidence": list_evidence(case_id),
    }), 201
