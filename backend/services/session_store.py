"""
Encrypted, TTL-bounded persistent forensic session store.
Protects cached multimodal session files at rest with Fernet (AES-128-CBC + HMAC-SHA256).
"""
import base64
import hashlib
import json
import os
import time
import uuid
from pathlib import Path
from typing import Dict, Any, Optional

from cryptography.fernet import Fernet, InvalidToken
from werkzeug.utils import secure_filename

from config import STORAGE_DIR, SECURITY_CONFIG


def _build_fernet() -> Fernet:
    raw_secret = SECURITY_CONFIG.get("session_encryption_key") or SECURITY_CONFIG["jwt_secret_key"]
    digest = hashlib.sha256(raw_secret.encode("utf-8")).digest()
    key = base64.urlsafe_b64encode(digest)
    return Fernet(key)


class SessionStore:
    """In-memory + encrypted disk-persisted JSON store with TTL expiration."""

    def __init__(self, sessions_dir: Optional[Path] = None, ttl_seconds: int = 86400):
        self._store: Dict[str, Dict[str, Any]] = {}
        self._sessions_dir = Path(sessions_dir) if sessions_dir else (STORAGE_DIR / "sessions")
        self._sessions_dir.mkdir(parents=True, exist_ok=True)
        self._ttl = ttl_seconds
        self._fernet = _build_fernet()

    def _session_path(self, session_id: str) -> Path:
        safe_sid = secure_filename(session_id) or "session"
        return self._sessions_dir / f"session_{safe_sid}.enc"

    def _sweep_expired(self) -> None:
        now = time.time()
        expired = [k for k, v in self._store.items() if now - v.get("timestamp", 0) > self._ttl]
        for k in expired:
            self._store.pop(k, None)
        for p in self._sessions_dir.glob("session_*.enc"):
            try:
                if now - p.stat().st_mtime > self._ttl:
                    p.unlink(missing_ok=True)
            except OSError:
                pass

    def create_session(self, data: Dict[str, Any], session_id: Optional[str] = None) -> str:
        self._sweep_expired()
        sid = secure_filename(session_id) if session_id else str(uuid.uuid4())
        entry = {"data": data, "timestamp": time.time()}
        self._store[sid] = entry

        token = self._fernet.encrypt(json.dumps(entry).encode("utf-8"))
        session_path = self._session_path(sid)
        session_path.write_bytes(token)
        try:
            os.chmod(session_path, 0o600)
        except OSError:
            pass
        return sid

    def get_session(self, session_id: str) -> Optional[Dict[str, Any]]:
        self._sweep_expired()
        sid = secure_filename(session_id)
        if sid in self._store:
            entry = self._store[sid]
            if time.time() - entry.get("timestamp", 0) <= self._ttl:
                return entry.get("data")
            self._store.pop(sid, None)

        session_path = self._session_path(sid)
        if session_path.is_file():
            try:
                decrypted = self._fernet.decrypt(session_path.read_bytes())
                entry = json.loads(decrypted.decode("utf-8"))
                if time.time() - entry.get("timestamp", 0) <= self._ttl:
                    self._store[sid] = entry
                    return entry.get("data")
                session_path.unlink(missing_ok=True)
            except (InvalidToken, ValueError, OSError):
                return None
        return None


session_store = SessionStore()
