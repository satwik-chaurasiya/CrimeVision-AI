"""
Authentication, Argon2id password hashing, JWT tokens, and RBAC / IDOR access decorators.
"""
import hmac
from datetime import datetime, timedelta, timezone
from functools import wraps
from typing import Dict, Any, Optional

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError, InvalidHashError
from flask import request, jsonify, g

from config import SECURITY_CONFIG
from models.database import get_case

_ph = PasswordHasher()


def hash_password(plain_password: str) -> str:
    """Hash a plaintext password using Argon2id."""
    return _ph.hash(plain_password)


def verify_password(password_hash: str, plain_password: str) -> bool:
    """Verify a plaintext password against an Argon2id hash."""
    try:
        return _ph.verify(password_hash, plain_password)
    except (VerifyMismatchError, InvalidHashError):
        return False


def create_access_token(user: Dict[str, Any]) -> str:
    """Issue a signed HS256 JWT token for an authenticated user."""
    now = datetime.now(timezone.utc)
    payload = {
        "sub": user["user_id"],
        "email": user["email"],
        "name": user["name"],
        "role": user.get("role", "investigator"),
        "iat": now,
        "exp": now + timedelta(hours=SECURITY_CONFIG["jwt_exp_hours"]),
    }
    return jwt.encode(payload, SECURITY_CONFIG["jwt_secret_key"], algorithm="HS256")


def decode_access_token(token: str) -> Optional[Dict[str, Any]]:
    """Decode and validate a JWT access token."""
    try:
        return jwt.decode(token, SECURITY_CONFIG["jwt_secret_key"], algorithms=["HS256"])
    except jwt.PyJWTError:
        return None


def _extract_request_user() -> Optional[Dict[str, Any]]:
    auth_header = request.headers.get("Authorization", "")
    token = ""
    if auth_header.lower().startswith("bearer "):
        token = auth_header[7:].strip()
    elif request.cookies.get("cv_session"):
        token = request.cookies.get("cv_session", "").strip()
    if not token:
        return None
    return decode_access_token(token)


def require_auth(fn):
    """Require a valid authenticated user via Bearer token or HttpOnly session cookie."""
    @wraps(fn)
    def wrapper(*args, **kwargs):
        user = _extract_request_user()
        if not user:
            return jsonify({"error": "Authentication required"}), 401
        g.current_user = user
        return fn(*args, **kwargs)
    return wrapper


def require_admin(fn):
    """Require either an admin-role JWT user or a valid X-Admin-Token header."""
    @wraps(fn)
    def wrapper(*args, **kwargs):
        expected = SECURITY_CONFIG.get("admin_api_key", "")
        provided = request.headers.get("X-Admin-Token", "")
        if expected and provided and hmac.compare_digest(provided, expected):
            g.current_user = {"sub": "admin-token", "role": "admin", "email": "admin@system"}
            return fn(*args, **kwargs)

        user = _extract_request_user()
        if not user:
            return jsonify({"error": "Authentication required"}), 401
        if user.get("role") != "admin":
            return jsonify({"error": "Forbidden: administrator privileges required"}), 403
        g.current_user = user
        return fn(*args, **kwargs)
    return wrapper


def authorize_case_access(case_id: str, user: Dict[str, Any]) -> Optional[tuple]:
    """Check case existence and ownership/admin access; returns (response, status) on failure or None."""
    case = get_case(case_id)
    if not case:
        return jsonify({"error": f"Case '{case_id}' not found"}), 404
    if user.get("role") == "admin":
        return None
    if case.get("owner_id") != user.get("sub"):
        return jsonify({"error": "Forbidden: you do not have access to this case"}), 403
    return None


def require_case_owner(fn):
    """Enforce authentication plus case ownership (prevents IDOR)."""
    @wraps(fn)
    def wrapper(case_id: str, *args, **kwargs):
        user = _extract_request_user()
        if not user:
            return jsonify({"error": "Authentication required"}), 401
        g.current_user = user
        err = authorize_case_access(case_id, user)
        if err is not None:
            return err
        return fn(case_id, *args, **kwargs)
    return wrapper


def require_internal_service(fn):
    """Authenticate internal Serverpod-to-Python worker calls via X-Service-Token."""
    @wraps(fn)
    def wrapper(*args, **kwargs):
        expected = SECURITY_CONFIG.get("internal_service_token", "")
        if not expected:
            return jsonify({"error": "Internal service token is not configured"}), 503
        provided = request.headers.get("X-Service-Token", "").strip()
        if not provided or not hmac.compare_digest(provided, expected):
            return jsonify({"error": "Unauthorized internal service call"}), 401
        return fn(*args, **kwargs)
    return wrapper
