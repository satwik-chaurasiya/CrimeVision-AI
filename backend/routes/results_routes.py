"""
Results, Media Serving, Timeline, and PDF Forensic Report Routes.
"""
from pathlib import Path
from flask import Blueprint, jsonify, send_file, abort

from config import OUTPUT_DIR
from models.database import get_case_bundle
from services.report_service import ReportService

results_bp = Blueprint("results", __name__, url_prefix="/api/results")
_report_service = ReportService()


@results_bp.route("/<case_id>", methods=["GET"])
def get_case_results(case_id: str):
    """Return full multimodal intelligence bundle for a case."""
    bundle = get_case_bundle(case_id)
    if not bundle:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    return jsonify(bundle), 200


@results_bp.route("/<case_id>/timeline", methods=["GET"])
def get_case_timeline(case_id: str):
    """Return unified chronological timeline for a case."""
    bundle = get_case_bundle(case_id)
    if not bundle:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    timeline = (bundle.get("fusion") or {}).get("timeline", [])
    return jsonify({"case_id": case_id, "timeline": timeline}), 200


@results_bp.route("/<case_id>/report/pdf", methods=["GET"])
def download_case_pdf(case_id: str):
    """Generate and return a forensic PDF intelligence report for the case."""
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
def serve_case_media(case_id: str, subdir: str, filename: str):
    """Serve annotated evidence images or extracted video keyframes safely."""
    if subdir not in ("annotated", "keyframes"):
        abort(404)
    base_dir = (OUTPUT_DIR / case_id / subdir).resolve()
    target = (base_dir / filename).resolve()
    if not str(target).startswith(str(base_dir)) or not target.is_file():
        abort(404)
    return send_file(str(target))
