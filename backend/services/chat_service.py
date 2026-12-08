"""
Persistent AI-Powered Forensic Chat Service.
Answers investigator queries grounded in the case's multimodal evidence,
chronological timeline, crime classification, and prior conversation history.
"""
from typing import Dict, Any, List, Tuple

from models.database import get_case_bundle, add_chat_message, get_chat_history
from utils.groq_utils import get_groq_client, get_config
from utils.logger import setup_logger

logger = setup_logger("chat_service")


class ChatService:
    """Context-aware investigative Q&A backed by persistent SQLite chat history."""

    def _build_evidence_context(self, bundle: Dict[str, Any]) -> Tuple[str, List[str]]:
        case = bundle["case"]
        fusion = bundle.get("fusion") or {}
        cls = fusion.get("classification") or {}
        timeline = fusion.get("timeline") or []
        images = bundle.get("image_analyses") or []
        videos = bundle.get("video_analyses") or []
        audios = bundle.get("audio_analyses") or []

        citations: List[str] = []
        lines = [
            f"Case: {case['case_id']} - {case['title']}",
            f"Description: {case.get('description', '')}",
            f"Executive Summary: {fusion.get('executive_summary', 'Not yet fused.')}",
            f"Primary Crime Classification: {cls.get('primary_classification', 'Pending')} "
            f"(Confidence: {cls.get('confidence', 0):.0%}, Severity: {cls.get('severity', 'Unknown')})",
        ]

        for img in images:
            citations.append(f"Image:{img.get('filename')}")
            lines.append(
                f"- Image '{img.get('filename')}': Scene={img.get('scene_classification', {}).get('primary_scene')}, "
                f"People={img.get('people_count')}, Weapons={img.get('weapons_detected')}, "
                f"Summary={img.get('refined_summary', '').replace(chr(10), ' ')}"
            )

        for vid in videos:
            citations.append(f"Video:{vid.get('filename')}")
            lines.append(
                f"- Video '{vid.get('filename')}': Duration={vid.get('duration_sec')}s, "
                f"Scene={vid.get('dominant_scene')}, MaxPeople={vid.get('max_people_detected')}, "
                f"MaxWeapons={vid.get('max_weapons_detected')}, PeakMotion={vid.get('peak_motion_intensity')}"
            )

        for aud in audios:
            citations.append(f"Audio:{aud.get('filename')}")
            lines.append(
                f"- Audio '{aud.get('filename')}': Transcript=\"{aud.get('transcript', '')}\", "
                f"Entities={aud.get('forensic_entities', {})}"
            )

        if timeline:
            lines.append("Timeline Events:")
            for ev in timeline[:12]:
                lines.append(f"  [{ev['timestamp_formatted']}] ({ev['modality']}) {ev['event_title']}: {ev['details']}")

        return "\n".join(lines), citations

    def _local_forensic_answer(self, question: str, bundle: Dict[str, Any]) -> str:
        """Deterministic evidence-grounded forensic responder when Groq API is unavailable."""
        q = question.lower()
        fusion = bundle.get("fusion") or {}
        cls = fusion.get("classification") or {}
        timeline = fusion.get("timeline") or []
        images = bundle.get("image_analyses") or []
        videos = bundle.get("video_analyses") or []
        audios = bundle.get("audio_analyses") or []
        hypotheses = fusion.get("hypotheses") or []

        if any(k in q for k in ("weapon", "gun", "knife", "armed")):
            img_weapons = [w for i in images for w in i.get("weapons_detected", [])]
            vid_weapons = [w for v in videos for ev in v.get("events", []) for w in ev.get("weapons_detected", [])]
            aud_weapons = [w for a in audios for w in a.get("forensic_entities", {}).get("weapon_mentions", [])]
            if img_weapons or vid_weapons or aud_weapons:
                return (
                    f"Weapon indicators found across evidence: "
                    f"Visual detections={sorted(set(img_weapons + vid_weapons)) or ['None']}; "
                    f"Audio/witness mentions={sorted(set(aud_weapons)) or ['None']}."
                )
            return "No weapon objects or weapon mentions were detected across the currently analyzed evidence."

        if any(k in q for k in ("people", "person", "suspect", "who", "how many")):
            img_p = sum(i.get("people_count", 0) for i in images)
            vid_p = max([v.get("max_people_detected", 0) for v in video_analyses_or(videos)], default=0)
            return (
                f"Visual analysis detected {img_p} total human subject instance(s) across {len(images)} image(s), "
                f"and up to {vid_p} concurrent subject(s) in analyzed video footage."
            )

        if any(k in q for k in ("audio", "witness", "say", "transcript", "hear", "sound")):
            if not audios:
                return "No audio evidence or witness statements have been analyzed for this case yet."
            summaries = [f"{a.get('filename')}: \"{a.get('transcript')}\"" for a in audios]
            return "Witness & audio findings: " + " | ".join(summaries)

        if any(k in q for k in ("timeline", "when", "sequence", "order", "unfold", "event")):
            if not timeline:
                return "The chronological timeline is empty. Run multimodal analysis first to reconstruct events."
            steps = [f"[{e['timestamp_formatted']}] ({e['modality']}) {e['event_title']}" for e in timeline[:6]]
            return "Chronological forensic sequence: " + " -> ".join(steps)

        if any(k in q for k in ("crime", "classify", "type", "severity", "hypothesis", "scenario")):
            if not cls:
                return "Crime classification has not been generated yet. Trigger multimodal fusion to compute scores."
            hyp_text = f" Top hypothesis: {hypotheses[0]['title']} — {hypotheses[0]['narrative']}" if hypotheses else ""
            return (
                f"Primary classification is {cls.get('primary_classification')} "
                f"({cls.get('confidence', 0):.0%} confidence, {cls.get('severity')} severity).{hyp_text}"
            )

        return fusion.get(
            "executive_summary",
            f"Case contains {len(images)} image(s), {len(videos)} video(s), and {len(audios)} audio item(s). "
            "Ask about weapons, people, timeline events, witness transcripts, or crime classification.",
        )

    def ask(self, case_id: str, user_message: str) -> Dict[str, Any]:
        """Process an investigator's question, persist both turns, and return the response."""
        bundle = get_case_bundle(case_id)
        if not bundle:
            raise ValueError(f"Case '{case_id}' not found")

        add_chat_message(case_id, "user", user_message)
        context_text, citations = self._build_evidence_context(bundle)
        history = get_chat_history(case_id)

        answer = None
        try:
            client = get_groq_client()
            config = get_config()
            if client is not None:
                system_prompt = (
                    "You are CrimeVision AI, a precise forensic intelligence assistant. "
                    "Answer the investigator's question strictly using the provided multimodal case evidence. "
                    "Cite specific filenames and timestamps when available.\n\n"
                    f"CASE EVIDENCE CONTEXT:\n{context_text}"
                )
                messages = [{"role": "system", "content": system_prompt}]
                for h in history[-8:]:
                    messages.append({"role": h["role"], "content": h["content"]})

                completion = client.chat.completions.create(
                    model=config["groq_model"],
                    messages=messages,
                    temperature=0.2,
                    max_tokens=450,
                )
                answer = completion.choices[0].message.content.strip()
        except Exception as exc:
            logger.debug("Groq chat fallback (%s)", exc)

        if not answer:
            answer = self._local_forensic_answer(user_message, bundle)

        assistant_msg = add_chat_message(case_id, "assistant", answer, citations=citations[:6])
        return {
            "reply": assistant_msg,
            "history": get_chat_history(case_id),
        }


def video_analyses_or(videos: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    return videos or []
