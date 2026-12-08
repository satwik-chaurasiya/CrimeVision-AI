"""
Multimodal Fusion and Forensic Intelligence Generation Service.
Fuses visual detections, video event timelines, and witness audio transcripts into:
1. Unified Chronological Forensic Timeline
2. Crime Classification probabilities & severity assessment
3. Plausible Scenario Hypotheses
"""
import json
from typing import Dict, Any, List, Optional

from utils.logger import setup_logger
from utils.groq_utils import get_groq_client, get_config

logger = setup_logger("fusion_service")


def _format_ts(seconds: float) -> str:
    mins = int(seconds // 60)
    secs = seconds % 60
    return f"{mins:02d}:{secs:05.2f}"


class FusionService:
    """Combines image, video, and audio evidence into unified forensic intelligence."""

    def _check_consistency(
        self,
        vision_results: List[Dict[str, Any]],
        audio_results: List[Dict[str, Any]],
        text_results: Optional[List[Dict[str, Any]]] = None,
    ) -> Dict[str, Any]:
        """Cross-check consistency across visual scenes, audio facts, and text entities."""
        text_results = text_results or []
        consistency: Dict[str, Any] = {"overall_score": 0.5, "matches": [], "conflicts": []}

        vision_scenes = {
            (v.get("scene_classification", {}).get("primary_scene", "") or v.get("dominant_scene", "")).lower()
            for v in (vision_results or [])
        }
        audio_locs = {
            str(loc).lower()
            for res in (audio_results or [])
            for loc in (res.get("facts", {}).get("locations", []) + res.get("facts", {}).get("where", []))
            if loc and str(loc).lower() != "unknown"
        }
        text_locs = {
            str(loc).lower()
            for res in text_results
            for loc in res.get("entities", {}).get("locations", [])
            if loc
        }

        audio_text_matches = audio_locs.intersection(text_locs)
        if audio_text_matches:
            consistency["matches"].append({
                "type": "location",
                "values": sorted(audio_text_matches),
                "sources": ["audio", "text"],
            })

        # Check visual scene vs audio location overlap
        scene_tokens = {tok for s in vision_scenes for tok in s.replace("/", " ").split() if len(tok) > 3}
        vis_aud_matches = scene_tokens.intersection(audio_locs)
        if vis_aud_matches:
            consistency["matches"].append({
                "type": "scene_corroboration",
                "values": sorted(vis_aud_matches),
                "sources": ["vision", "audio"],
            })

        # Weapon corroboration check
        vis_weapons = any(v.get("weapon_count", 0) > 0 or v.get("max_weapons_detected", 0) > 0 for v in (vision_results or []))
        aud_weapons = any(a.get("forensic_entities", {}).get("weapon_mentions") for a in (audio_results or []))
        if vis_weapons and aud_weapons:
            consistency["matches"].append({
                "type": "weapon_corroboration",
                "values": ["weapon_detected_and_reported"],
                "sources": ["vision", "audio"],
            })
        elif vis_weapons != aud_weapons and vision_results and audio_results:
            consistency["conflicts"].append({
                "type": "weapon_discrepancy",
                "detail": "Weapon detected in one modality without explicit confirmation in the other.",
            })

        matches = len(consistency["matches"])
        consistency["overall_score"] = round(min(1.0, 0.5 + 0.2 * matches - 0.1 * len(consistency["conflicts"])), 2) if (matches or consistency["conflicts"]) else 0.5
        return consistency

    def _add_uncertainty_markers(self, events: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
        """Assign forensic certainty levels and temporal uncertainty markers to timeline events."""
        for event in events:
            confidence = float(event.get("confidence", 0.72 if event.get("modality") == "video" else 0.65))
            if confidence >= 0.8:
                event["certainty"] = "high"
            elif confidence >= 0.6:
                event["certainty"] = "medium"
            else:
                event["certainty"] = "low"

            has_ts = event.get("has_timestamp", event.get("timestamp_sec") is not None)
            event["temporal_uncertainty"] = "known" if has_ts else "unknown"
        return events

    def build_unified_timeline(
        self,
        image_analyses: List[Dict[str, Any]],
        video_analyses: List[Dict[str, Any]],
        audio_analyses: List[Dict[str, Any]],
    ) -> List[Dict[str, Any]]:
        """Construct a chronologically sorted multimodal timeline."""
        events: List[Dict[str, Any]] = []

        # 1. Visual scene snapshot events
        for idx, img in enumerate(image_analyses):
            ts = round(idx * 0.5, 2)
            scene = img.get("scene_classification", {}).get("primary_scene", "Crime Scene")
            weapons = img.get("weapons_detected", [])
            people = img.get("people_count", 0)
            events.append({
                "timestamp_sec": ts,
                "timestamp_formatted": _format_ts(ts),
                "modality": "image",
                "source": img.get("filename", f"image_{idx + 1}"),
                "event_title": f"Photographic Scene Capture ({scene})",
                "details": img.get("refined_summary") or img.get("raw_caption", ""),
                "indicators": {
                    "people": people,
                    "weapons": weapons,
                    "scene": scene,
                },
                "severity": "high" if weapons else ("medium" if people > 0 else "low"),
            })

        # 2. Video chronological keyframe events
        for vid in video_analyses:
            vid_name = vid.get("filename", "video_evidence")
            for ev in vid.get("events", []):
                ts = float(ev.get("timestamp_sec", 0.0))
                weapons = ev.get("weapons_detected", [])
                motion = ev.get("motion_intensity", 0.0)
                events.append({
                    "timestamp_sec": ts,
                    "timestamp_formatted": ev.get("timestamp_formatted", _format_ts(ts)),
                    "modality": "video",
                    "source": vid_name,
                    "event_title": ev.get("action_label", "Video Observation"),
                    "details": ev.get("description", ""),
                    "indicators": {
                        "people": ev.get("people_count", 0),
                        "weapons": weapons,
                        "motion_intensity": motion,
                        "scene": ev.get("scene", ""),
                    },
                    "keyframe_url": ev.get("keyframe_url"),
                    "severity": "high" if weapons or motion > 0.14 else ("medium" if motion > 0.06 else "low"),
                })

        # 3. Audio witness & acoustic events
        for aud in audio_analyses:
            aud_name = aud.get("filename", "audio_evidence")
            entities = aud.get("forensic_entities", {})
            urgency = entities.get("urgency_score", 0.2)
            for seg in aud.get("segments", []):
                ts = float(seg.get("start", 0.0))
                events.append({
                    "timestamp_sec": ts,
                    "timestamp_formatted": seg.get("timestamp_formatted", _format_ts(ts)),
                    "modality": "audio",
                    "source": aud_name,
                    "event_title": "Audio / Witness Statement Segment",
                    "details": seg.get("text", ""),
                    "indicators": {
                        "weapon_mentions": entities.get("weapon_mentions", []),
                        "violence_actions": entities.get("violence_actions", []),
                        "urgency_score": urgency,
                    },
                    "severity": "high" if urgency >= 0.5 else ("medium" if urgency >= 0.3 else "low"),
                })

        events.sort(key=lambda e: (e["timestamp_sec"], 0 if e["modality"] == "video" else 1))
        return self._add_uncertainty_markers(events)

    def classify_crime(
        self,
        image_analyses: List[Dict[str, Any]],
        video_analyses: List[Dict[str, Any]],
        audio_analyses: List[Dict[str, Any]],
    ) -> Dict[str, Any]:
        """Score and rank likely crime classifications using multimodal evidence cues."""
        scores = {
            "Robbery": 0.10,
            "Assault": 0.10,
            "Burglary / Forced Entry": 0.08,
            "Theft / Larceny": 0.12,
            "Accident / Hazard": 0.08,
            "Suspicious Incident": 0.15,
        }

        total_weapons = sum(i.get("weapon_count", 0) for i in image_analyses) + sum(
            v.get("max_weapons_detected", 0) for v in video_analyses
        )
        max_people = max(
            [i.get("people_count", 0) for i in image_analyses]
            + [v.get("max_people_detected", 0) for v in video_analyses]
            + [0]
        )
        peak_motion = max([v.get("peak_motion_intensity", 0.0) for v in video_analyses] + [0.0])
        scenes = [i.get("scene_classification", {}).get("primary_scene", "").lower() for i in image_analyses] + [
            v.get("dominant_scene", "").lower() for v in video_analyses
        ]

        weapon_mentions: List[str] = []
        violence_mentions: List[str] = []
        property_mentions: List[str] = []
        distress_mentions: List[str] = []

        for aud in audio_analyses:
            ent = aud.get("forensic_entities", {})
            weapon_mentions.extend(ent.get("weapon_mentions", []))
            violence_mentions.extend(ent.get("violence_actions", []))
            property_mentions.extend(ent.get("property_actions", []))
            distress_mentions.extend(ent.get("distress_markers", []))

        if total_weapons > 0 or weapon_mentions:
            scores["Robbery"] += 0.34
            scores["Assault"] += 0.32
        if violence_mentions or distress_mentions or (peak_motion > 0.12 and max_people >= 2):
            scores["Assault"] += 0.28
            scores["Robbery"] += 0.14
        if property_mentions:
            scores["Robbery"] += 0.22
            scores["Theft / Larceny"] += 0.26
            scores["Burglary / Forced Entry"] += 0.20
        if any("store" in s or "bank" in s for s in scenes):
            scores["Robbery"] += 0.18
            scores["Theft / Larceny"] += 0.16
        if any("alley" in s or "bedroom" in s or "hallway" in s for s in scenes):
            scores["Burglary / Forced Entry"] += 0.14
        if any("road" in s or "parking" in s for s in scenes) and total_weapons == 0 and not violence_mentions:
            scores["Accident / Hazard"] += 0.25

        total_score = sum(scores.values()) or 1.0
        distribution = [
            {"category": cat, "probability": round(val / total_score, 4)}
            for cat, val in sorted(scores.items(), key=lambda kv: kv[1], reverse=True)
        ]

        primary = distribution[0]
        if total_weapons > 0 or len(violence_mentions) >= 2:
            severity = "Critical"
        elif weapon_mentions or violence_mentions or peak_motion > 0.12:
            severity = "High"
        elif property_mentions or max_people >= 1:
            severity = "Moderate"
        else:
            severity = "Low"

        return {
            "primary_classification": primary["category"],
            "confidence": primary["probability"],
            "severity": severity,
            "distribution": distribution,
            "llm_reasoning": self._groq_classify_rationale(
                primary["category"], severity, total_weapons, max_people, peak_motion, weapon_mentions, violence_mentions, property_mentions
            ),
            "supporting_signals": {
                "visual_weapons_detected": total_weapons,
                "max_subjects_in_scene": max_people,
                "peak_video_motion": round(peak_motion, 4),
                "audio_weapon_mentions": sorted(set(weapon_mentions)),
                "audio_violence_cues": sorted(set(violence_mentions)),
                "audio_property_cues": sorted(set(property_mentions)),
            },
        }

    def _groq_classify_rationale(
        self,
        primary_category: str,
        severity: str,
        weapons: int,
        people: int,
        peak_motion: float,
        weapon_mentions: List[str],
        violence_mentions: List[str],
        property_mentions: List[str],
    ) -> str:
        """Generate Groq LLM forensic classification rationale when API key is configured."""
        try:
            client = get_groq_client()
            config = get_config()
            if client is not None:
                prompt = (
                    f"In 2 objective forensic sentences, justify classifying this incident as '{primary_category}' "
                    f"(severity: {severity}) given visual weapons={weapons}, max subjects={people}, "
                    f"peak motion={peak_motion:.2f}, audio weapons={weapon_mentions}, "
                    f"violence cues={violence_mentions}, property cues={property_mentions}."
                )
                resp = client.chat.completions.create(
                    model=config["groq_model"],
                    messages=[{"role": "user", "content": prompt}],
                    temperature=0.2,
                    max_tokens=140,
                )
                text = resp.choices[0].message.content.strip()
                if text:
                    return text
        except Exception as exc:
            logger.debug("Groq classification rationale fallback (%s)", exc)

        return (
            f"Classification '{primary_category}' ({severity} severity) is supported by "
            f"{people} subject(s), {weapons} visual weapon indicator(s), peak video motion {peak_motion:.2f}, "
            f"and {len(weapon_mentions) + len(violence_mentions) + len(property_mentions)} audio/witness forensic cue(s)."
        )

    def generate_hypotheses(
        self,
        classification: Dict[str, Any],
        timeline: List[Dict[str, Any]],
        image_analyses: List[Dict[str, Any]],
        video_analyses: List[Dict[str, Any]],
        audio_analyses: List[Dict[str, Any]],
    ) -> List[Dict[str, Any]]:
        """Generate multiple plausible forensic scenario hypotheses."""
        try:
            client = get_groq_client()
            config = get_config()
            if client is not None and timeline:
                compact_tl = [
                    f"[{e['timestamp_formatted']}] ({e['modality']}) {e['event_title']}: {e['details']}"
                    for e in timeline[:12]
                ]
                prompt = (
                    "As a senior forensic reconstruction analyst, produce exactly 3 plausible scenario hypotheses "
                    "based on the multimodal evidence below. Return valid JSON list of objects with keys: "
                    "title, likelihood (High/Medium/Low), narrative, supporting_evidence (list of strings).\n\n"
                    f"Classification: {classification['primary_classification']} (severity: {classification['severity']})\n"
                    f"Timeline:\n" + "\n".join(compact_tl)
                )
                resp = client.chat.completions.create(
                    model=config["groq_model"],
                    messages=[{"role": "user", "content": prompt}],
                    temperature=0.3,
                    max_tokens=700,
                )
                raw = resp.choices[0].message.content.strip()
                if raw.startswith("```"):
                    raw = raw.strip("`").lstrip("json").strip()
                parsed = json.loads(raw)
                if isinstance(parsed, list) and parsed:
                    return parsed[:4]
        except Exception as exc:
            logger.debug("Using local hypothesis generator (%s)", exc)

        signals = classification.get("supporting_signals", {})
        primary = classification.get("primary_classification", "Suspicious Incident")
        weapons = signals.get("visual_weapons_detected", 0) + len(signals.get("audio_weapon_mentions", []))
        people = signals.get("max_subjects_in_scene", 0)
        motion = signals.get("peak_video_motion", 0.0)

        hypotheses = [
            {
                "title": f"Primary Reconstruction: {primary}",
                "likelihood": "High",
                "narrative": (
                    f"Multimodal evidence aligns with a {primary.lower()} sequence involving "
                    f"{max(1, people)} observed individual(s)"
                    + (f" and {weapons} weapon indicator(s)." if weapons else ".")
                ),
                "supporting_evidence": [
                    f"Primary classification confidence: {classification['confidence']:.0%}",
                    f"{len(timeline)} chronological timeline event(s) correlated across modalities",
                ],
            },
            {
                "title": "Escalated Confrontation / Defensive Struggle",
                "likelihood": "Medium" if (motion > 0.08 or signals.get("audio_violence_cues")) else "Low",
                "narrative": (
                    "Rapid kinetic activity and vocal/acoustic urgency markers suggest a sudden confrontation "
                    "or defensive reaction rather than prolonged covert activity."
                ),
                "supporting_evidence": [
                    f"Peak video motion intensity: {motion:.2f}",
                    f"Audio violence cues: {', '.join(signals.get('audio_violence_cues') or ['None detected'])}",
                ],
            },
            {
                "title": "Planned Entry / Opportunistic Extraction",
                "likelihood": "Medium" if signals.get("audio_property_cues") else "Low",
                "narrative": (
                    "Spatial entry context and property-related cues indicate targeted access to valuables "
                    "followed by rapid egress from the primary scene."
                ),
                "supporting_evidence": [
                    f"Property cues: {', '.join(signals.get('audio_property_cues') or ['Scene inspection'])}",
                    f"Analyzed media count: {len(image_analyses)} image(s), {len(video_analyses)} video(s), {len(audio_analyses)} audio item(s)",
                ],
            },
        ]
        return hypotheses

    def build_3d_reconstruction(
        self,
        image_analyses: List[Dict[str, Any]],
        video_analyses: List[Dict[str, Any]],
        classification: Dict[str, Any],
    ) -> Dict[str, Any]:
        """Aggregate 3D scene entities and video motion trajectories for Three.js visualization."""
        entities: List[Dict[str, Any]] = []
        trajectories: List[List[float]] = []
        env_name = "Crime Scene Environment"

        for img in image_analyses:
            s3d = img.get("scene_3d")
            if s3d:
                env_name = s3d.get("scene_environment", env_name)
                for ent in s3d.get("entities", []):
                    entities.append({**ent, "source": img.get("filename", "image")})

        for vid in video_analyses:
            env_name = vid.get("dominant_scene", env_name)
            for ev in vid.get("events", []):
                # Derive approximate spatial point per video timestamp from first person/object bbox
                dets = ev.get("detections", [])
                if dets:
                    x1, y1, x2, y2 = dets[0]["bbox"]
                    wx = round((((x1 + x2) / 2.0) / 480.0 - 0.5) * 10.0, 2)
                    wz = round(((y2 / 360.0) - 0.5) * 8.0, 2)
                    trajectories.append([wx, 0.15, wz])

        return {
            "scene_environment": env_name,
            "primary_classification": classification.get("primary_classification"),
            "bounds": {"width": 12, "depth": 10, "height": 4},
            "entities": entities,
            "motion_trajectory": trajectories,
        }

    def fuse_case(
        self,
        case_meta: Dict[str, Any],
        image_analyses: List[Dict[str, Any]],
        video_analyses: List[Dict[str, Any]],
        audio_analyses: List[Dict[str, Any]],
    ) -> Dict[str, Any]:
        """Run complete multimodal fusion for a case."""
        timeline = self.build_unified_timeline(image_analyses, video_analyses, audio_analyses)
        classification = self.classify_crime(image_analyses, video_analyses, audio_analyses)
        hypotheses = self.generate_hypotheses(classification, timeline, image_analyses, video_analyses, audio_analyses)
        scene_3d = self.build_3d_reconstruction(image_analyses, video_analyses, classification)
        consistency = self._check_consistency(image_analyses + video_analyses, audio_analyses, [])

        executive_summary = (
            f"Case '{case_meta.get('title', case_meta.get('case_id'))}' analyzed across "
            f"{len(image_analyses)} image(s), {len(video_analyses)} video(s), and {len(audio_analyses)} audio source(s). "
            f"Primary assessment indicates {classification['primary_classification']} "
            f"({classification['confidence']:.0%} confidence, {classification['severity']} severity) "
            f"with {len(timeline)} reconstructed timeline events."
        )

        return {
            "executive_summary": executive_summary,
            "classification": classification,
            "consistency": consistency,
            "timeline": timeline,
            "hypotheses": hypotheses,
            "scene_3d": scene_3d,
            "modality_counts": {
                "images": len(image_analyses),
                "videos": len(video_analyses),
                "audio": len(audio_analyses),
            },
        }
