"""
Persistent AI-Powered Forensic Chat Routes (Access-Controlled & Validated).
"""
from typing import Literal
from flask import Blueprint, request, jsonify
from pydantic import BaseModel, Field, ValidationError

from models.database import get_chat_history, clear_chat_history
from services.chat_service import ChatService
from utils.auth import require_case_owner

chat_bp = Blueprint("chat", __name__, url_prefix="/api/chat")
_chat_service = ChatService()


class ChatQueryPayload(BaseModel):
    message: str = Field(default="", max_length=2000)
    question: str = Field(default="", max_length=2000)
    mode: Literal["all", "video", "image", "audio"] = "all"


@chat_bp.route("/<case_id>", methods=["GET"])
@require_case_owner
def get_history_endpoint(case_id: str):
    """Retrieve persistent chat history for an authorized investigation case."""
    return jsonify({"case_id": case_id, "history": get_chat_history(case_id)}), 200


@chat_bp.route("/<case_id>", methods=["POST"])
@require_case_owner
def post_chat_endpoint(case_id: str):
    """Ask a natural-language forensic question grounded in authorized case evidence."""
    try:
        data = ChatQueryPayload.model_validate(request.get_json(silent=True) or {})
    except ValidationError as exc:
        return jsonify({"error": "Invalid chat request", "details": exc.errors()}), 400

    message = (data.message or data.question).strip()
    if not message:
        return jsonify({"error": "Message text is required"}), 400

    result = _chat_service.ask(case_id, message, mode=data.mode)
    return jsonify({"status": "ok", **result}), 200


@chat_bp.route("/<case_id>", methods=["DELETE"])
@require_case_owner
def delete_history_endpoint(case_id: str):
    """Clear persistent chat history for an authorized case."""
    clear_chat_history(case_id)
    return jsonify({"status": "cleared", "case_id": case_id}), 200
