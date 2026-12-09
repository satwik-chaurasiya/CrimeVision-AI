"""
Results, Media Serving, Timeline, and PDF Forensic Report Routes (Access-Controlled).
"""
from flask import Blueprint, jsonify, send_file, abort
from werkzeug.utils import secure_filename

from config import OUTPUT_DIR
from models.database import get_case_bundle
from services.report_service import ReportService
from utils.auth import require_case_owner

results_bp = Blueprint("results", __name__, url_prefix="/api/results")
_report_service = ReportService()


@results_bp.route("/<case_id>", methods=["GET"])
@require_case_owner
def get_case_results(case_id: str):
    """Return full multimodal intelligence bundle for an authorized case."""
    bundle = get_case_bundle(case_id)
    if not bundle:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    return jsonify(bundle), 200


@results_bp.route("/<case_id>/timeline", methods=["GET"])
@require_case_owner
def get_case_timeline(case_id: str):
    """Return unified chronological timeline for an authorized case."""
    bundle = get_case_bundle(case_id)
    if not bundle:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    timeline = (bundle.get("fusion") or {}).get("timeline", [])
    return jsonify({"case_id": case_id, "timeline": timeline}), 200


@results_bp.route("/<case_id>/report/pdf", methods=["GET"])
@require_case_owner
def download_case_pdf(case_id: str):
    """Generate and return a forensic PDF intelligence report for the authorized case."""
    bundle = get_case_bundle(case_id)
    if not bundle:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404

    pdf_path = _report_service.generate_pdf_report(bundle)
    return send_file(
        str(pdf_path),
        mimetype="application/pdf",
        as_attachment=True,
        download_name=pdf_path.name,
    )


@results_bp.route("/<case_id>/media/<subdir>/<filename>", methods=["GET"])
@require_case_owner
def serve_case_media(case_id: str, subdir: str, filename: str):
    """Serve annotated evidence images or extracted video keyframes safely."""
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
