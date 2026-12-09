"""
Flask Blueprint for video analysis and chronological event timeline generation (Access-Controlled).
"""
from flask import Blueprint, request, jsonify, g
from video_module.video_service import VideoService
from models.database import save_video_analysis, get_evidence_item
from utils.auth import require_auth, authorize_case_access
from utils.file_handler import save_uploaded_file

video_analysis_bp = Blueprint("video_analysis", __name__, url_prefix="/api/video")
_video_service = VideoService()


@video_analysis_bp.route("/analyze", methods=["POST"])
@require_auth
def analyze_video_endpoint():
    """Analyze an uploaded video file or an existing authorized video evidence item."""
    json_body = request.get_json(silent=True) or {}
    case_id = request.form.get("case_id") or json_body.get("case_id")
    evidence_id = request.form.get("evidence_id") or json_body.get("evidence_id")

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
        if saved["media_type"] != "video":
            return jsonify({"error": "Uploaded file is not a supported video format"}), 400
        result = _video_service.analyze_video(saved["file_path"], case_id=case_id, evidence_id=saved["evidence_id"])
        save_video_analysis(case_id, result)
        return jsonify({"status": "success", "analysis": result}), 200

    if not evidence_id:
        return jsonify({"error": "Provide either a video 'file' or 'evidence_id'"}), 400

    item = get_evidence_item(case_id, evidence_id)
    if not item:
        return jsonify({"error": f"Evidence '{evidence_id}' not found in case '{case_id}'"}), 404

    result = _video_service.analyze_video(item["file_path"], case_id=case_id, evidence_id=evidence_id)
    save_video_analysis(case_id, result)
    return jsonify({"status": "success", "analysis": result}), 200
