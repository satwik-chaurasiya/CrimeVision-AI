"""
Flask Blueprint for audio evidence analysis and witness transcript submission.
"""
from flask import Blueprint, request, jsonify
from audio_module.audio_service import AudioService
from models.database import get_case, save_audio_analysis, get_evidence_item
from utils.file_handler import save_uploaded_file

audio_analysis_bp = Blueprint("audio_analysis", __name__, url_prefix="/api/audio")
_audio_service = AudioService()


@audio_analysis_bp.route("/analyze", methods=["POST"])
def analyze_audio_endpoint():
    """Analyze an uploaded audio file or existing evidence item for a case."""
    case_id = request.form.get("case_id") or (request.json or {}).get("case_id")
    evidence_id = request.form.get("evidence_id") or (request.json or {}).get("evidence_id")
    hint_transcript = request.form.get("hint_transcript") or (request.json or {}).get("hint_transcript")

    if "file" in request.files:
        if not case_id:
            return jsonify({"error": "case_id is required when uploading audio"}), 400
        if not get_case(case_id):
            return jsonify({"error": f"Case '{case_id}' not found"}), 404
        saved = save_uploaded_file(request.files["file"], case_id)
        if saved["media_type"] != "audio":
            return jsonify({"error": "Uploaded file is not a supported audio format"}), 400
        result = _audio_service.analyze_audio(saved["file_path"], evidence_id=saved["evidence_id"], hint_transcript=hint_transcript)
        save_audio_analysis(case_id, result)
        return jsonify({"status": "success", "analysis": result}), 200

    if not case_id or not evidence_id:
        return jsonify({"error": "Provide either an audio 'file' or both 'case_id' and 'evidence_id'"}), 400

    item = get_evidence_item(case_id, evidence_id)
    if not item:
        return jsonify({"error": f"Evidence '{evidence_id}' not found in case '{case_id}'"}), 404

    result = _audio_service.analyze_audio(item["file_path"], evidence_id=evidence_id, hint_transcript=hint_transcript)
    save_audio_analysis(case_id, result)
    return jsonify({"status": "success", "analysis": result}), 200


@audio_analysis_bp.route("/transcript", methods=["POST"])
def analyze_transcript_endpoint():
    """Analyze a text witness statement and attach it to the case's audio/witness findings."""
    payload = request.get_json(silent=True) or {}
    case_id = payload.get("case_id")
    transcript = payload.get("transcript", "").strip()
    speaker = payload.get("speaker", "Witness")

    if not case_id or not transcript:
        return jsonify({"error": "Both 'case_id' and 'transcript' are required"}), 400
    if not get_case(case_id):
        return jsonify({"error": f"Case '{case_id}' not found"}), 404

    result = _audio_service.analyze_transcript_text(transcript, speaker=speaker)
    save_audio_analysis(case_id, result)
    return jsonify({"status": "success", "analysis": result}), 200
