"""
Groq LLM client helper for forensic caption refinement, scenario reasoning, and chat.
Falls back cleanly when GROQ_API_KEY is not configured or package is unavailable.
"""
from typing import Optional, Dict, Any
from config import GROQ_CONFIG
from utils.logger import setup_logger

logger = setup_logger("groq_utils")

_groq_client = None


def get_config() -> Dict[str, Any]:
    """Return active Groq configuration dictionary."""
    return dict(GROQ_CONFIG)


def get_groq_client() -> Optional[Any]:
    """Return a singleton Groq client if API key and SDK are available, else None."""
    global _groq_client
    api_key = GROQ_CONFIG.get("api_key", "").strip()
    if not api_key:
        return None

    if _groq_client is not None:
        return _groq_client

    try:
        from groq import Groq
        _groq_client = Groq(api_key=api_key)
        logger.info("Initialized Groq client with model %s", GROQ_CONFIG["groq_model"])
        return _groq_client
    except Exception as exc:
        logger.warning("Groq client unavailable (%s); using local forensic reasoning fallback.", exc)
        return None
