"""
Persistent AI-Powered Forensic Chat Routes.
"""
from flask import Blueprint, request, jsonify
from models.database import get_case, get_chat_history, clear_chat_history
from services.chat_service import ChatService

chat_bp = Blueprint("chat", __name__, url_prefix="/api/chat")
_chat_service = ChatService()


@chat_bp.route("/<case_id>", methods=["GET"])
def get_history_endpoint(case_id: str):
    """Retrieve persistent chat history for an investigation case."""
    if not get_case(case_id):
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    return jsonify({"case_id": case_id, "history": get_chat_history(case_id)}), 200


@chat_bp.route("/<case_id>", methods=["POST"])
def post_chat_endpoint(case_id: str):
    """Ask a natural-language forensic question grounded in case evidence."""
    if not get_case(case_id):
        return jsonify({"error": f"Case '{case_id}' not found"}), 404

    payload = request.get_json(silent=True) or {}
    message = (payload.get("message") or payload.get("question") or "").strip()
    mode = (payload.get("mode") or "all").strip()
    if not message:
        return jsonify({"error": "Message text is required"}), 400

    result = _chat_service.ask(case_id, message, mode=mode)
    return jsonify({"status": "ok", **result}), 200


@chat_bp.route("/<case_id>", methods=["DELETE"])
def delete_history_endpoint(case_id: str):
    """Clear persistent chat history for a case."""
    if not get_case(case_id):
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    clear_chat_history(case_id)
    return jsonify({"status": "cleared", "case_id": case_id}), 200
