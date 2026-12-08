"""
Audio crime intelligence extraction, 'Who/Where/When' fact mapping,
and multilingual translation (English, Hindi, Telugu, French).
"""
import json
import re
from typing import Dict, Any, List

from utils.groq_utils import get_groq_client, get_config
from utils.logger import setup_logger

logger = setup_logger("audio_crime_analysis")

SUPPORTED_LANGUAGES = ("English", "Hindi", "Telugu", "French")


def extract_crime_intelligence(text: str) -> Dict[str, Any]:
    """Extract Who, Where, When, suspect description, and actions from transcript text."""
    try:
        client = get_groq_client()
        config = get_config()
        if client is not None and text.strip():
            prompt = (
                "Extract structured forensic intelligence from this witness transcript. "
                "Return valid JSON with keys: suspect_description (string), location (string), "
                "time_reference (string), actions_detected (list of strings), "
                "who (list of strings), locations (list of strings).\n\n"
                f"Transcript:\n{text}"
            )
            res = client.chat.completions.create(
                model=config["groq_model"],
                messages=[{"role": "user", "content": prompt}],
                temperature=0.1,
                max_tokens=300,
            )
            raw = res.choices[0].message.content.strip()
            if raw.startswith("```"):
                raw = raw.strip("`").lstrip("json").strip()
            parsed = json.loads(raw)
            if isinstance(parsed, dict):
                return parsed
    except Exception as exc:
        logger.debug("Local crime intelligence extraction fallback (%s)", exc)

    lower = text.lower()
    locations = [
        loc for loc in ("store", "counter", "street", "road", "alley", "bedroom", "office", "hallway", "kitchen", "bank", "parking")
        if re.search(rf"\b{loc}\b", lower)
    ]
    time_refs = re.findall(r"\b(?:\d{1,2}:\d{2}(?:\s?[ap]m)?|\d+\s?(?:seconds?|minutes?))\b", lower)
    actions = [
        act for act in ("entered", "threatened", "grabbed", "stole", "fled", "yelled", "screamed", "shot", "stabbed", "ran", "broke", "attacked")
        if re.search(rf"\b{act}\b", lower)
    ]
    who = [
        w for w in ("suspect", "clerk", "cashier", "witness", "driver", "assailant", "victim", "individual", "man", "woman")
        if re.search(rf"\b{w}\b", lower)
    ]
    weapons = [
        wp for wp in ("knife", "gun", "pistol", "rifle", "blade", "bat", "weapon", "firearm")
        if re.search(rf"\b{wp}\b", lower)
    ]

    suspect_desc = "Unidentified individual"
    if who or weapons:
        suspect_desc = f"{who[0].title() if who else 'Individual'}" + (
            f" armed with {', '.join(weapons)}" if weapons else ""
        )

    return {
        "suspect_description": suspect_desc,
        "location": locations[0].title() if locations else "Unspecified Location",
        "locations": locations,
        "time_reference": time_refs[0] if time_refs else "Not explicitly stated",
        "actions_detected": actions,
        "who": who or ["Witness / Subject"],
    }


def generate_summary(text: str) -> str:
    """Generate a concise one-line forensic intelligence summary."""
    try:
        client = get_groq_client()
        config = get_config()
        if client is not None and text.strip():
            res = client.chat.completions.create(
                model=config["groq_model"],
                messages=[{
                    "role": "user",
                    "content": f"Write a single objective forensic summary sentence for:\n{text}",
                }],
                temperature=0.1,
                max_tokens=100,
            )
            out = res.choices[0].message.content.strip()
            if out:
                return out
    except Exception:
        pass

    clean = " ".join(text.strip().split())
    return (clean[:180] + "...") if len(clean) > 180 else (clean or "No speech content detected.")


def translate_transcript(text: str) -> Dict[str, str]:
    """
    Provide multilingual transcript views for English, Hindi, Telugu, and French.
    Uses Groq LLM when available; falls back to detected-language preservation with clean annotations.
    """
    if not text.strip():
        return {lang: "" for lang in SUPPORTED_LANGUAGES}

    try:
        client = get_groq_client()
        config = get_config()
        if client is not None:
            prompt = (
                "Translate the following witness transcript accurately into English, Hindi, Telugu, and French. "
                "Return valid JSON with exact keys: English, Hindi, Telugu, French.\n\n"
                f"Text:\n{text}"
            )
            res = client.chat.completions.create(
                model=config["groq_model"],
                messages=[{"role": "user", "content": prompt}],
                temperature=0.1,
                max_tokens=900,
            )
            raw = res.choices[0].message.content.strip()
            if raw.startswith("```"):
                raw = raw.strip("`").lstrip("json").strip()
            parsed = json.loads(raw)
            if isinstance(parsed, dict) and all(k in parsed for k in SUPPORTED_LANGUAGES):
                return {k: str(parsed[k]) for k in SUPPORTED_LANGUAGES}
    except Exception as exc:
        logger.debug("Multilingual translation fallback (%s)", exc)

    return {
        "English": text.strip(),
        "Hindi": f"[Hindi translation requires GROQ_API_KEY] {text.strip()}",
        "Telugu": f"[Telugu translation requires GROQ_API_KEY] {text.strip()}",
        "French": f"[French translation requires GROQ_API_KEY] {text.strip()}",
    }
