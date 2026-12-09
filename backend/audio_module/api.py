"""
Flask Blueprint for audio evidence analysis and witness transcript submission (Access-Controlled).
"""
from flask import Blueprint, request, jsonify, g
from pydantic import BaseModel, Field, ValidationError

from audio_module.audio_service import AudioService
from models.database import save_audio_analysis, get_evidence_item
from utils.auth import require_auth, authorize_case_access
from utils.file_handler import save_uploaded_file

audio_analysis_bp = Blueprint("audio_analysis", __name__, url_prefix="/api/audio")
_audio_service = AudioService()


class TranscriptPayload(BaseModel):
    case_id: str = Field(min_length=1, max_length=64)
    transcript: str = Field(min_length=1, max_length=15000)
    speaker: str = Field(default="Witness", max_length=80)


@audio_analysis_bp.route("/analyze", methods=["POST"])
@require_auth
def analyze_audio_endpoint():
    """Analyze an uploaded audio file or existing evidence item for an authorized case."""
    json_body = request.get_json(silent=True) or {}
    case_id = request.form.get("case_id") or json_body.get("case_id")
    evidence_id = request.form.get("evidence_id") or json_body.get("evidence_id")
    hint_transcript = (request.form.get("hint_transcript") or json_body.get("hint_transcript") or "")[:5000] or None

    if not case_id:
        return jsonify({"error": "case_id is required"}), 400
    err = authorize_case_access(case_id, g.current_user)
    if err is not None:
        return err

    if "file" in request.files:
        try:
            saved = save_uploaded_file(request.files["file"], case_id)
        except ValueError as exc:
            return jsonify({"error": str(exc)}), 400
        if saved["media_type"] != "audio":
            return jsonify({"error": "Uploaded file is not a supported audio format"}), 400
        result = _audio_service.analyze_audio(saved["file_path"], evidence_id=saved["evidence_id"], hint_transcript=hint_transcript)
        save_audio_analysis(case_id, result)
        return jsonify({"status": "success", "analysis": result}), 200

    if not evidence_id:
        return jsonify({"error": "Provide either an audio 'file' or 'evidence_id'"}), 400

    item = get_evidence_item(case_id, evidence_id)
    if not item:
        return jsonify({"error": f"Evidence '{evidence_id}' not found in case '{case_id}'"}), 404

    result = _audio_service.analyze_audio(item["file_path"], evidence_id=evidence_id, hint_transcript=hint_transcript)
    save_audio_analysis(case_id, result)
    return jsonify({"status": "success", "analysis": result}), 200


@audio_analysis_bp.route("/transcript", methods=["POST"])
@require_auth
def analyze_transcript_endpoint():
    """Analyze a text witness statement and attach it to an authorized case."""
    try:
        data = TranscriptPayload.model_validate(request.get_json(silent=True) or {})
    except ValidationError as exc:
        return jsonify({"error": "Invalid transcript payload", "details": exc.errors()}), 400

    err = authorize_case_access(data.case_id, g.current_user)
    if err is not None:
        return err

    result = _audio_service.analyze_transcript_text(data.transcript.strip(), speaker=data.speaker.strip())
    save_audio_analysis(data.case_id, result)
    return jsonify({"status": "success", "analysis": result}), 200
