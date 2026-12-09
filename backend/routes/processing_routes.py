"""
Processing Orchestration Routes for CrimeVision AI.
Runs single-modality analysis and full multimodal case reconstruction + fusion.
"""
from flask import Blueprint, request, jsonify, g
from pydantic import BaseModel, Field, ValidationError

from models.database import (
    get_case,
    list_evidence,
    get_evidence_item,
    save_image_analysis,
    save_video_analysis,
    save_audio_analysis,
    save_fusion_result,
    update_case_status,
    get_case_bundle,
)
from services.vision_service import VisionService
from services.fusion_service import FusionService
from audio_module.audio_service import AudioService
from video_module.video_service import VideoService
from utils.auth import require_auth, require_case_owner, authorize_case_access
from utils.file_handler import save_uploaded_file
from utils.logger import setup_logger

logger = setup_logger("processing_routes")
processing_bp = Blueprint("processing", __name__, url_prefix="/api/process")

_vision_service = VisionService()
_audio_service = AudioService()
_video_service = VideoService(vision_service=_vision_service)
_fusion_service = FusionService()


class ProcessCasePayload(BaseModel):
    witness_transcript: str = Field(default="", max_length=10000)
    force: bool = False


@processing_bp.route("/image", methods=["POST"])
@require_auth
def process_image_endpoint():
    """Analyze a single image either by upload or existing authorized case evidence ID."""
    case_id = request.form.get("case_id") or (request.get_json(silent=True) or {}).get("case_id")
    evidence_id = request.form.get("evidence_id") or (request.get_json(silent=True) or {}).get("evidence_id")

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
        if saved["media_type"] != "image":
            return jsonify({"error": "Uploaded file is not an image"}), 400
        res = _vision_service.analyze_image(saved["file_path"], case_id=case_id, evidence_id=saved["evidence_id"])
        save_image_analysis(case_id, res)
        return jsonify({"status": "success", "analysis": res}), 200

    if not evidence_id:
        return jsonify({"error": "Provide either 'file' or 'evidence_id'"}), 400

    item = get_evidence_item(case_id, evidence_id)
    if not item:
        return jsonify({"error": f"Evidence '{evidence_id}' not found"}), 404

    res = _vision_service.analyze_image(item["file_path"], case_id=case_id, evidence_id=evidence_id)
    save_image_analysis(case_id, res)
    return jsonify({"status": "success", "analysis": res}), 200


@processing_bp.route("/case/<case_id>", methods=["POST"])
@processing_bp.route("/complete/<case_id>", methods=["POST"])
@require_case_owner
def process_full_case_endpoint(case_id: str):
    """Run multimodal analysis across all uploaded case evidence and execute fusion."""
    try:
        payload = ProcessCasePayload.model_validate(request.get_json(silent=True) or {})
    except ValidationError as exc:
        return jsonify({"error": "Invalid processing payload", "details": exc.errors()}), 400

    witness_text = payload.witness_transcript.strip()
    force_reprocess = payload.force

    update_case_status(case_id, "processing")

    if witness_text:
        t_res = _audio_service.analyze_transcript_text(witness_text, speaker="Investigator Note / Witness")
        save_audio_analysis(case_id, t_res)

    evidence_items = list_evidence(case_id)
    for item in evidence_items:
        if item.get("analysis") and not force_reprocess:
            continue
        mtype = item["media_type"]
        fpath = item.get("file_path", "")
        if not fpath:
            continue
        try:
            if mtype == "image":
                res = _vision_service.analyze_image(fpath, case_id=case_id, evidence_id=item["evidence_id"])
                save_image_analysis(case_id, res)
            elif mtype == "video":
                res = _video_service.analyze_video(fpath, case_id=case_id, evidence_id=item["evidence_id"])
                save_video_analysis(case_id, res)
            elif mtype == "audio":
                res = _audio_service.analyze_audio(fpath, evidence_id=item["evidence_id"])
                save_audio_analysis(case_id, res)
        except Exception as exc:
            logger.exception("Error processing %s (%s): %s", item["original_filename"], mtype, exc)

    bundle = get_case_bundle(case_id)
    fusion_res = _fusion_service.fuse_case(
        bundle["case"],
        bundle["image_analyses"],
        bundle["video_analyses"],
        bundle["audio_analyses"],
    )
    save_fusion_result(case_id, fusion_res)

    updated_bundle = get_case_bundle(case_id)
    return jsonify({"status": "completed", "bundle": updated_bundle}), 200


@processing_bp.route("/fuse/<case_id>", methods=["POST"])
@require_case_owner
def fuse_case_endpoint(case_id: str):
    """Recompute multimodal fusion and scenario hypotheses for an already processed case."""
    bundle = get_case_bundle(case_id)
    if not bundle:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404

    fusion_res = _fusion_service.fuse_case(
        bundle["case"],
        bundle["image_analyses"],
        bundle["video_analyses"],
        bundle["audio_analyses"],
    )
    save_fusion_result(case_id, fusion_res)
    return jsonify({"status": "fused", "fusion": fusion_res}), 200
