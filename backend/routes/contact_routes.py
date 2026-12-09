"""
Contact Form API Routes for CrimeVision AI.
Public POST with Pydantic validation & honeypot; Admin-only GET for viewing PII submissions.
"""
import os
import re
import smtplib
from email.message import EmailMessage
from flask import Blueprint, request, jsonify
from pydantic import BaseModel, Field, ValidationError

from models.database import save_contact_submission, list_contact_submissions
from utils.auth import require_admin
from utils.logger import setup_logger

logger = setup_logger("contact_routes")
contact_bp = Blueprint("contact", __name__, url_prefix="/api/contact")

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


class ContactPayload(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    email: str = Field(min_length=5, max_length=180)
    subject: str = Field(default="General Inquiry", max_length=200)
    message: str = Field(min_length=10, max_length=4000)
    website: str = Field(default="", max_length=200)


def _maybe_send_smtp_notification(submission: dict) -> bool:
    smtp_host = os.getenv("SMTP_HOST", "").strip()
    smtp_to = os.getenv("CONTACT_NOTIFY_EMAIL", "").strip()
    if not smtp_host or not smtp_to:
        return False
    try:
        port = int(os.getenv("SMTP_PORT", "587"))
        user = os.getenv("SMTP_USER", "").strip()
        password = os.getenv("SMTP_PASS", "").strip()
        msg = EmailMessage()
        msg["Subject"] = f"[CrimeVision AI Contact] {submission['subject']}"
        msg["From"] = user or smtp_to
        msg["To"] = smtp_to
        msg.set_content(
            f"From: {submission['name']} <{submission['email']}>\n\n{submission['message']}"
        )
        with smtplib.SMTP(smtp_host, port, timeout=10) as server:
            server.starttls()
            if user and password:
                server.login(user, password)
            server.send_message(msg)
        return True
    except Exception as exc:
        logger.warning("SMTP contact notification skipped/failed: %s", exc)
        return False


@contact_bp.route("", methods=["POST"])
def submit_contact():
    """Accept and store a contact form submission."""
    raw = request.get_json(silent=True) or {}
    if (raw.get("website") or "").strip():
        return jsonify({"status": "received", "message": "Thank you for your inquiry."}), 201

    try:
        data = ContactPayload.model_validate(raw)
    except ValidationError as exc:
        return jsonify({"error": "Please enter a valid name, email, and message (10+ chars).", "details": exc.errors()}), 400

    email = data.email.strip()
    if not EMAIL_RE.match(email):
        return jsonify({"error": "Please provide a valid email address."}), 400

    record = save_contact_submission(
        name=data.name.strip(),
        email=email,
        subject=data.subject.strip() or "General Inquiry",
        message=data.message.strip(),
    )
    emailed = _maybe_send_smtp_notification(record)
    logger.info("Stored contact inquiry #%s (emailed=%s)", record["id"], emailed)
    return jsonify({
        "status": "received",
        "submission_id": record["id"],
        "emailed": emailed,
        "message": "Your message has been received and logged.",
    }), 201


@contact_bp.route("", methods=["GET"])
@require_admin
def get_contacts():
    """Admin-only: return logged contact inquiries."""
    items = list_contact_submissions()
    return jsonify({"count": len(items), "submissions": items}), 200
