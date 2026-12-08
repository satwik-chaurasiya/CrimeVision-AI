"""
Audio forensics service - Whisper transcription, acoustic energy profiling,
acoustic event detection, and NLP forensic keyword/entity extraction.
"""
import re
import wave
import numpy as np
from pathlib import Path
from typing import Dict, Any, List, Optional

from utils.logger import setup_logger
from utils.model_loader import load_whisper_model
from utils.groq_utils import get_groq_client, get_config
from audio_module.crime_analysis import (
    extract_crime_intelligence,
    generate_summary,
    translate_transcript,
)

logger = setup_logger("audio_service")

FORENSIC_LEXICON = {
    "weapon_mentions": ["gun", "pistol", "rifle", "knife", "blade", "weapon", "bat", "crowbar", "firearm", "shotgun"],
    "violence_actions": ["shot", "fired", "stabbed", "hit", "struck", "pushed", "threatened", "grabbed", "attacked", "screamed", "yelled", "struggled"],
    "property_actions": ["stole", "grabbed", "broke", "smashed", "forced", "entered", "fled", "ran", "drove", "snatched", "robbed"],
    "distress_markers": ["help", "stop", "please", "police", "911", "hurt", "bleeding", "emergency"],
}


def _format_ts(seconds: float) -> str:
    mins = int(seconds // 60)
    secs = seconds % 60
    return f"{mins:02d}:{secs:05.2f}"


class AudioService:
    """Service for witness audio transcription and acoustic forensic analysis."""

    def __init__(self):
        self.whisper = None

    def _ensure_model(self):
        if self.whisper is None:
            self.whisper = load_whisper_model()

    def _read_audio_samples(self, audio_path: str) -> Dict[str, Any]:
        """Load waveform using soundfile, librosa, or stdlib wave fallback."""
        path = Path(audio_path)
        if path.suffix.lower() == ".wav":
            try:
                with wave.open(str(path), "rb") as wf:
                    sr = wf.getframerate()
                    n_frames = wf.getnframes()
                    n_channels = wf.getnchannels()
                    sampwidth = wf.getsampwidth()
                    raw = wf.readframes(n_frames)
                dtype = np.int16 if sampwidth == 2 else (np.uint8 if sampwidth == 1 else np.int32)
                samples = np.frombuffer(raw, dtype=dtype).astype(np.float32)
                if sampwidth == 1:
                    samples = (samples - 128.0) / 128.0
                elif sampwidth == 2:
                    samples = samples / 32768.0
                else:
                    samples = samples / 2147483648.0
                if n_channels > 1:
                    samples = samples.reshape(-1, n_channels).mean(axis=1)
                duration = n_frames / float(max(1, sr))
                return {"samples": samples, "sample_rate": sr, "duration_sec": round(duration, 2)}
            except Exception as exc:
                logger.debug("wave read failed (%s), trying soundfile/librosa", exc)

        try:
            import soundfile as sf
            samples, sr = sf.read(str(path), always_2d=False)
            if samples.ndim > 1:
                samples = np.mean(samples, axis=1)
            duration = len(samples) / float(max(1, sr))
            return {"samples": samples.astype(np.float32), "sample_rate": int(sr), "duration_sec": round(duration, 2)}
        except Exception:
            pass

        try:
            import librosa
            samples, sr = librosa.load(str(path), sr=16000, mono=True)
            duration = len(samples) / float(max(1, sr))
            return {"samples": samples.astype(np.float32), "sample_rate": int(sr), "duration_sec": round(duration, 2)}
        except Exception as exc:
            logger.warning("Could not decode audio samples (%s); returning empty envelope.", exc)
            return {"samples": np.zeros(16000, dtype=np.float32), "sample_rate": 16000, "duration_sec": 1.0}

    def _extract_acoustic_profile(self, samples: np.ndarray, sr: int, duration: float) -> Dict[str, Any]:
        """Compute downsampled RMS energy envelope and detect acoustic spikes (impulses/shouts)."""
        n_bins = 32
        if len(samples) < n_bins:
            envelope = [0.0] * n_bins
        else:
            chunks = np.array_split(np.abs(samples), n_bins)
            envelope = [round(float(np.sqrt(np.mean(c ** 2))), 4) for c in chunks]

        mean_rms = float(np.mean(envelope)) if envelope else 0.0
        peak_rms = float(np.max(envelope)) if envelope else 0.0
        spike_threshold = max(0.08, mean_rms * 1.85)

        acoustic_events: List[Dict[str, Any]] = []
        bin_dur = duration / float(max(1, n_bins))
        for idx, amp in enumerate(envelope):
            if amp >= spike_threshold:
                ts = round(idx * bin_dur, 2)
                event_type = "High-Amplitude Impulse / Potential Impact or Shout" if amp > mean_rms * 2.5 else "Elevated Vocal / Acoustic Activity"
                acoustic_events.append({
                    "timestamp_sec": ts,
                    "timestamp_formatted": _format_ts(ts),
                    "event_type": event_type,
                    "amplitude": amp,
                })

        return {
            "energy_envelope": envelope,
            "mean_rms": round(mean_rms, 4),
            "peak_rms": round(peak_rms, 4),
            "acoustic_events": acoustic_events,
        }

    def extract_forensic_entities(self, text: str) -> Dict[str, Any]:
        """Extract forensic cues, weapons, violent actions, property actions, and time cues."""
        lower = text.lower()
        found: Dict[str, List[str]] = {}
        for category, terms in FORENSIC_LEXICON.items():
            hits = sorted({t for t in terms if re.search(rf"\b{re.escape(t)}\b", lower)})
            found[category] = hits

        time_mentions = re.findall(r"\b(?:\d{1,2}:\d{2}(?:\s?[ap]m)?|\d+\s?(?:seconds?|minutes?))\b", lower)
        total_indicators = sum(len(v) for v in found.values())
        urgency_score = min(1.0, round(0.15 + 0.18 * len(found["weapon_mentions"]) + 0.14 * len(found["violence_actions"]) + 0.10 * len(found["distress_markers"]), 2))

        return {
            **found,
            "time_mentions": time_mentions,
            "indicator_count": total_indicators,
            "urgency_score": urgency_score,
        }

    def summarize_transcript(self, transcript: str, entities: Dict[str, Any]) -> str:
        """Summarize witness transcript using Groq LLM when configured, else rule-based summary."""
        try:
            client = get_groq_client()
            config = get_config()
            if client is not None and transcript.strip():
                prompt = (
                    "Summarize the following forensic witness/surveillance audio transcript in 2 concise, "
                    "objective investigative sentences highlighting actors, actions, weapons, and timing.\n\n"
                    f"Transcript:\n{transcript}"
                )
                res = client.chat.completions.create(
                    model=config["groq_model"],
                    messages=[{"role": "user", "content": prompt}],
                    temperature=0.2,
                    max_tokens=180,
                )
                text = res.choices[0].message.content.strip()
                if text:
                    return text
        except Exception as exc:
            logger.debug("Groq audio summary fallback (%s)", exc)

        weapons = entities.get("weapon_mentions", [])
        actions = entities.get("violence_actions", []) + entities.get("property_actions", [])
        parts = []
        if actions:
            parts.append(f"Audio evidence references action indicators ({', '.join(actions[:4])}).")
        if weapons:
            parts.append(f"Potential weapon mentions identified: {', '.join(weapons)}.")
        if not parts:
            parts.append("Audio recording processed for acoustic spikes and witness statement extraction.")
        return " ".join(parts)

    def extract_key_events_timeline(self, segments: List[Dict[str, Any]], acoustic: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Build a structured timeline of key forensic audio and witness events (Milestone 3.2)."""
        timeline: List[Dict[str, Any]] = []
        for seg in segments:
            text = seg.get("text", "")
            ent = self.extract_forensic_entities(text)
            if ent["weapon_mentions"]:
                cat = "Weapon Reference"
                sev = "high"
            elif ent["violence_actions"] or ent["distress_markers"]:
                cat = "Threat / Distress Statement"
                sev = "high"
            elif ent["property_actions"]:
                cat = "Suspect Action / Egress"
                sev = "medium"
            else:
                cat = "Witness / Audio Segment"
                sev = "low"

            timeline.append({
                "timestamp_sec": seg.get("start", 0.0),
                "timestamp_formatted": seg.get("timestamp_formatted", "00:00.00"),
                "event_type": cat,
                "severity": sev,
                "description": text,
                "keywords": ent["weapon_mentions"] + ent["violence_actions"] + ent["property_actions"],
            })

        for spike in acoustic.get("acoustic_events", []):
            timeline.append({
                "timestamp_sec": spike["timestamp_sec"],
                "timestamp_formatted": spike["timestamp_formatted"],
                "event_type": "Acoustic Spike",
                "severity": "medium" if spike["amplitude"] < 0.4 else "high",
                "description": f"{spike['event_type']} (RMS={spike['amplitude']})",
                "keywords": [],
            })

        timeline.sort(key=lambda item: item["timestamp_sec"])
        return timeline

    def analyze_audio(self, audio_path: str, evidence_id: Optional[str] = None, hint_transcript: Optional[str] = None) -> Dict[str, Any]:
        """Transcribe audio, compute acoustic profile, and extract forensic indicators."""
        self._ensure_model()
        audio_info = self._read_audio_samples(audio_path)
        samples = audio_info["samples"]
        sr = audio_info["sample_rate"]
        duration = audio_info["duration_sec"]

        acoustic = self._extract_acoustic_profile(samples, sr, duration)
        segments: List[Dict[str, Any]] = []
        transcript_text = ""

        if self.whisper.get("mode") == "whisper":
            try:
                result = self.whisper["model"].transcribe(str(audio_path))
                transcript_text = result.get("text", "").strip()
                for seg in result.get("segments", []):
                    segments.append({
                        "start": round(float(seg["start"]), 2),
                        "end": round(float(seg["end"]), 2),
                        "timestamp_formatted": _format_ts(float(seg["start"])),
                        "text": seg["text"].strip(),
                    })
            except Exception as exc:
                logger.warning("Whisper transcription failed (%s); falling back.", exc)

        if not transcript_text:
            if hint_transcript:
                transcript_text = hint_transcript.strip()
                segments = [{
                    "start": 0.0,
                    "end": duration,
                    "timestamp_formatted": _format_ts(0.0),
                    "text": transcript_text,
                }]
            elif acoustic["acoustic_events"]:
                ev_desc = "; ".join(
                    f"[{e['timestamp_formatted']}] {e['event_type']}" for e in acoustic["acoustic_events"][:4]
                )
                transcript_text = f"[Acoustic Analysis Mode] Detected {len(acoustic['acoustic_events'])} significant acoustic spike(s): {ev_desc}."
                segments = [
                    {
                        "start": e["timestamp_sec"],
                        "end": min(duration, round(e["timestamp_sec"] + 0.5, 2)),
                        "timestamp_formatted": e["timestamp_formatted"],
                        "text": e["event_type"],
                    }
                    for e in acoustic["acoustic_events"]
                ]
            else:
                transcript_text = "[Acoustic Analysis Mode] Ambient background audio captured without high-amplitude speech bursts."
                segments = [{
                    "start": 0.0,
                    "end": duration,
                    "timestamp_formatted": "00:00.00",
                    "text": transcript_text,
                }]

        entities = self.extract_forensic_entities(transcript_text)
        summary = self.summarize_transcript(transcript_text, entities)
        key_events = self.extract_key_events_timeline(segments, acoustic)
        intelligence = extract_crime_intelligence(transcript_text)
        one_line_summary = generate_summary(transcript_text)
        translations = translate_transcript(transcript_text)

        facts = {
            "who": intelligence.get("who", ["Unknown"]),
            "where": [intelligence.get("location", "Unknown")],
            "when": [intelligence.get("time_reference", "Not specified")],
            "actions": intelligence.get("actions_detected", []),
            "locations": intelligence.get("locations", []),
            "suspect_description": intelligence.get("suspect_description", ""),
        }

        return {
            "evidence_id": evidence_id,
            "filename": Path(audio_path).name,
            "model_mode": self.whisper.get("mode", "heuristic_audio"),
            "duration_sec": duration,
            "sample_rate": sr,
            "transcript": transcript_text,
            "translations": translations,
            "one_line_summary": one_line_summary,
            "facts": facts,
            "segments": segments,
            "timeline": key_events,
            "acoustic_profile": acoustic,
            "forensic_entities": entities,
            "summary": summary,
        }

    def analyze_transcript_text(self, transcript: str, speaker: str = "Witness", duration_sec: float = 0.0) -> Dict[str, Any]:
        """Analyze a manually entered or imported witness transcript directly."""
        entities = self.extract_forensic_entities(transcript)
        summary = self.summarize_transcript(transcript, entities)
        intelligence = extract_crime_intelligence(transcript)
        one_line_summary = generate_summary(transcript)
        translations = translate_transcript(transcript)

        facts = {
            "who": intelligence.get("who", [speaker]),
            "where": [intelligence.get("location", "Unknown")],
            "when": [intelligence.get("time_reference", "Not specified")],
            "actions": intelligence.get("actions_detected", []),
            "locations": intelligence.get("locations", []),
            "suspect_description": intelligence.get("suspect_description", ""),
        }

        lines = [ln.strip() for ln in re.split(r"(?<=[.!?])\s+", transcript.strip()) if ln.strip()]
        segments = []
        for idx, line in enumerate(lines):
            ts = round(idx * 4.0, 2)
            segments.append({
                "start": ts,
                "end": round(ts + 4.0, 2),
                "timestamp_formatted": _format_ts(ts),
                "speaker": speaker,
                "text": line,
            })

        acoustic = {"energy_envelope": [], "mean_rms": 0.0, "peak_rms": 0.0, "acoustic_events": []}
        key_events = self.extract_key_events_timeline(segments, acoustic)

        return {
            "evidence_id": None,
            "filename": f"{speaker.lower().replace(' ', '_')}_statement.txt",
            "model_mode": "text_nlp",
            "duration_sec": duration_sec or round(len(lines) * 4.0, 2),
            "sample_rate": 0,
            "transcript": transcript.strip(),
            "translations": translations,
            "one_line_summary": one_line_summary,
            "facts": facts,
            "segments": segments,
            "timeline": key_events,
            "acoustic_profile": acoustic,
            "forensic_entities": entities,
            "summary": summary,
        }
