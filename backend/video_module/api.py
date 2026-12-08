"""
Flask Blueprint for video analysis and chronological event timeline generation.
"""
from flask import Blueprint, request, jsonify
from video_module.video_service import VideoService
from models.database import get_case, save_video_analysis, get_evidence_item
from utils.file_handler import save_uploaded_file

video_analysis_bp = Blueprint("video_analysis", __name__, url_prefix="/api/video")
_video_service = VideoService()


@video_analysis_bp.route("/analyze", methods=["POST"])
def analyze_video_endpoint():
    """Analyze an uploaded video file or an existing video evidence item."""
    case_id = request.form.get("case_id") or (request.json or {}).get("case_id")
    evidence_id = request.form.get("evidence_id") or (request.json or {}).get("evidence_id")

    if "file" in request.files:
        if not case_id:
            return jsonify({"error": "case_id is required when uploading video"}), 400
        if not get_case(case_id):
            return jsonify({"error": f"Case '{case_id}' not found"}), 404
        saved = save_uploaded_file(request.files["file"], case_id)
        if saved["media_type"] != "video":
            return jsonify({"error": "Uploaded file is not a supported video format"}), 400
        result = _video_service.analyze_video(saved["file_path"], case_id=case_id, evidence_id=saved["evidence_id"])
        save_video_analysis(case_id, result)
        return jsonify({"status": "success", "analysis": result}), 200

    if not case_id or not evidence_id:
        return jsonify({"error": "Provide either a video 'file' or both 'case_id' and 'evidence_id'"}), 400

    item = get_evidence_item(case_id, evidence_id)
    if not item:
        return jsonify({"error": f"Evidence '{evidence_id}' not found in case '{case_id}'"}), 404

    result = _video_service.analyze_video(item["file_path"], case_id=case_id, evidence_id=evidence_id)
    save_video_analysis(case_id, result)
    return jsonify({"status": "success", "analysis": result}), 200
