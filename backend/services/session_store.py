"""
Disk-backed JSON forensic session store for persistent scene querying across reloads.
"""
import json
import time
import uuid
from pathlib import Path
from typing import Dict, Any, Optional

from config import STORAGE_DIR


class SessionStore:
    """In-memory + disk-persisted JSON store for forensic session context."""

    def __init__(self, sessions_dir: Optional[Path] = None):
        self._store: Dict[str, Dict[str, Any]] = {}
        self._sessions_dir = Path(sessions_dir) if sessions_dir else (STORAGE_DIR / "sessions")
        self._sessions_dir.mkdir(parents=True, exist_ok=True)

    def create_session(self, data: Dict[str, Any], session_id: Optional[str] = None) -> str:
        sid = session_id or str(uuid.uuid4())
        entry = {"data": data, "timestamp": time.time()}
        self._store[sid] = entry

        session_path = self._sessions_dir / f"session_{sid}.json"
        with open(session_path, "w", encoding="utf-8") as f:
            json.dump(entry, f, indent=2)
        return sid

    def get_session(self, session_id: str) -> Optional[Dict[str, Any]]:
        if session_id in self._store:
            return self._store[session_id].get("data")

        session_path = self._sessions_dir / f"session_{session_id}.json"
        if session_path.is_file():
            with open(session_path, "r", encoding="utf-8") as f:
                entry = json.load(f)
            self._store[session_id] = entry
            return entry.get("data")
        return None


session_store = SessionStore()
