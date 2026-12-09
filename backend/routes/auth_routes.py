"""
Authentication Routes (Register, Login, Logout, Profile) with Argon2id + HttpOnly JWT Cookies.
"""
from flask import Blueprint, request, jsonify, make_response
from pydantic import BaseModel, EmailStr, Field, ValidationError

from config import SECURITY_CONFIG
from models.database import create_user, get_user_by_email, get_user_by_id
from utils.auth import hash_password, verify_password, create_access_token, require_auth
from flask import g

auth_bp = Blueprint("auth", __name__, url_prefix="/api/auth")


class RegisterPayload(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    email: str = Field(min_length=5, max_length=180)
    password: str = Field(min_length=8, max_length=128)


class LoginPayload(BaseModel):
    email: str = Field(min_length=5, max_length=180)
    password: str = Field(min_length=1, max_length=128)


def _set_session_cookie(response, token: str):
    response.set_cookie(
        "cv_session",
        token,
        httponly=True,
        samesite="Lax",
        secure=SECURITY_CONFIG["cookie_secure"],
        max_age=SECURITY_CONFIG["jwt_exp_hours"] * 3600,
        path="/",
    )
    return response


@auth_bp.route("/register", methods=["POST"])
def register():
    """Register a new investigator account (always assigned role='investigator')."""
    try:
        data = RegisterPayload.model_validate(request.get_json(silent=True) or {})
    except ValidationError as exc:
        return jsonify({"error": "Invalid registration input", "details": exc.errors()}), 400

    email = data.email.strip().lower()
    if "@" not in email or "." not in email.split("@")[-1]:
        return jsonify({"error": "Valid email address is required"}), 400

    if get_user_by_email(email):
        return jsonify({"error": "An account with this email already exists"}), 409

    pw_hash = hash_password(data.password)
    user = create_user(email=email, name=data.name.strip(), password_hash=pw_hash, role="investigator")
    token = create_access_token(user)

    resp = make_response(jsonify({"status": "registered", "user": user, "token": token}), 201)
    return _set_session_cookie(resp, token)


@auth_bp.route("/login", methods=["POST"])
def login():
    """Authenticate user with Argon2id verification and issue HttpOnly session cookie + JWT."""
    try:
        data = LoginPayload.model_validate(request.get_json(silent=True) or {})
    except ValidationError as exc:
        return jsonify({"error": "Invalid login payload", "details": exc.errors()}), 400

    user_with_hash = get_user_by_email(data.email)
    if not user_with_hash or not verify_password(user_with_hash["password_hash"], data.password):
        return jsonify({"error": "Invalid email or password"}), 401

    user_public = {k: v for k, v in user_with_hash.items() if k != "password_hash"}
    token = create_access_token(user_public)

    resp = make_response(jsonify({"status": "authenticated", "user": user_public, "token": token}), 200)
    return _set_session_cookie(resp, token)


@auth_bp.route("/logout", methods=["POST"])
def logout():
    """Clear the HttpOnly authentication cookie."""
    resp = make_response(jsonify({"status": "logged_out"}), 200)
    resp.delete_cookie("cv_session", path="/")
    return resp


@auth_bp.route("/me", methods=["GET"])
@require_auth
def me():
    """Return the currently authenticated user's profile."""
    user = get_user_by_id(g.current_user["sub"])
    if not user:
        return jsonify({"error": "User not found"}), 404
    return jsonify({"user": user}), 200
