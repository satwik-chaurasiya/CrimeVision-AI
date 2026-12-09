"""
Video analysis service - Keyframe extraction, optical motion/action detection,
per-frame object/weapon tracking, and chronological video event timeline generation.
"""
import cv2
import numpy as np
from pathlib import Path
from typing import Dict, Any, List, Optional

from config import PROCESSING_CONFIG, OUTPUT_DIR, TEMP_DIR
from services.vision_service import VisionService
from utils.logger import setup_logger

logger = setup_logger("video_service")


def _format_ts(seconds: float) -> str:
    mins = int(seconds // 60)
    secs = seconds % 60
    return f"{mins:02d}:{secs:05.2f}"


class VideoService:
    """Service for video frame extraction, action detection, and timeline construction."""

    def __init__(self, vision_service: Optional[VisionService] = None):
        self.vision_service = vision_service or VisionService()

    def _classify_motion_action(self, motion_score: float, people_count: int, weapon_count: int) -> str:
        if weapon_count > 0 and motion_score > 0.08:
            return "Armed Threat / Rapid Escalation"
        if weapon_count > 0:
            return "Weapon Visible in Frame"
        if motion_score > 0.14 and people_count >= 2:
            return "Physical Altercation / Rapid Pursuit"
        if motion_score > 0.07 and people_count >= 1:
            return "Subject Movement / Activity"
        if people_count >= 1:
            return "Subject Stationary / Observation"
        if motion_score > 0.08:
            return "Environmental Motion Detected"
        return "Static Scene / Baseline"

    def analyze_video(self, video_path: str, case_id: Optional[str] = None, evidence_id: Optional[str] = None) -> Dict[str, Any]:
        """Extract frames, run vision & motion analysis, and build a chronological event timeline."""
        cap = cv2.VideoCapture(str(video_path))
        if not cap.isOpened():
            raise ValueError(f"Unable to open video file: {video_path}")

        fps = float(cap.get(cv2.CAP_PROP_FPS) or 24.0)
        if fps <= 0:
            fps = 24.0
        total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT) or 0)
        duration_sec = round(total_frames / fps, 2) if total_frames > 0 else 0.0

        sample_fps = max(0.25, float(PROCESSING_CONFIG.get("video_sample_fps", 1.0)))
        frame_interval = max(1, int(round(fps / sample_fps)))
        max_frames = int(PROCESSING_CONFIG.get("max_video_frames", 24))

        stem = Path(video_path).stem
        frame_tmp_dir = TEMP_DIR / (case_id or "default") / f"frames_{stem}"
        frame_tmp_dir.mkdir(parents=True, exist_ok=True)

        keyframe_out_dir = OUTPUT_DIR / (case_id or "default") / "keyframes"
        keyframe_out_dir.mkdir(parents=True, exist_ok=True)

        events: List[Dict[str, Any]] = []
        prev_gray = None
        frame_idx = 0
        sampled_count = 0

        max_people = 0
        max_weapons = 0
        scene_votes: Dict[str, int] = {}

        while sampled_count < max_frames:
            ret, frame = cap.read()
            if not ret:
                break

            if frame_idx % frame_interval == 0:
                timestamp_sec = round(frame_idx / fps, 2)
                gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
                gray_small = cv2.resize(gray, (160, 90))

                if prev_gray is not None:
                    diff = cv2.absdiff(prev_gray, gray_small)
                    motion_score = round(float(np.mean(diff > 22)), 4)
                else:
                    motion_score = 0.0
                prev_gray = gray_small

                raw_frame_path = frame_tmp_dir / f"frame_{frame_idx:05d}.jpg"
                cv2.imwrite(str(raw_frame_path), frame)

                det = self.vision_service.detect_objects(str(raw_frame_path))
                scene = self.vision_service.classify_scene(str(raw_frame_path))

                people_count = det["people_count"]
                weapon_count = det["weapon_count"]
                max_people = max(max_people, people_count)
                max_weapons = max(max_weapons, weapon_count)

                primary_scene = scene["primary_scene"]
                scene_votes[primary_scene] = scene_votes.get(primary_scene, 0) + 1

                action_label = self._classify_motion_action(motion_score, people_count, weapon_count)

                annotated_filename = f"{stem}_f{frame_idx:05d}.webp"
                annotated_path = keyframe_out_dir / annotated_filename
                self.vision_service.annotate_image(str(raw_frame_path), det["detections"], str(annotated_path))

                keyframe_url = (
                    f"/api/results/{case_id}/media/keyframes/{annotated_filename}"
                    if case_id
                    else None
                )

                events.append({
                    "frame_index": frame_idx,
                    "timestamp_sec": timestamp_sec,
                    "timestamp_formatted": _format_ts(timestamp_sec),
                    "action_label": action_label,
                    "motion_intensity": motion_score,
                    "people_count": people_count,
                    "weapon_count": weapon_count,
                    "weapons_detected": det["weapons_detected"],
                    "scene": primary_scene,
                    "detections": det["detections"],
                    "keyframe_url": keyframe_url,
                    "description": (
                        f"{action_label} in {primary_scene} "
                        f"({people_count} person(s), {weapon_count} weapon indicator(s), motion={motion_score:.2f})."
                    ),
                })
                sampled_count += 1

            frame_idx += 1

        cap.release()
        if duration_sec == 0.0 and frame_idx > 0:
            duration_sec = round(frame_idx / fps, 2)

        dominant_scene = max(scene_votes, key=scene_votes.get) if scene_votes else "Unknown Environment"
        peak_motion = max((e["motion_intensity"] for e in events), default=0.0)

        # Milestone 4.2: Per-video crime type classification from second-by-second observations
        if max_weapons > 0 and peak_motion > 0.08:
            crime_type = "Armed Assault / Robbery"
            crime_conf = 0.86
        elif max_weapons > 0:
            crime_type = "Armed Threat / Weapon Possession"
            crime_conf = 0.78
        elif peak_motion > 0.14 and max_people >= 2:
            crime_type = "Physical Altercation / Assault"
            crime_conf = 0.74
        elif peak_motion > 0.06 and max_people >= 1:
            crime_type = "Suspicious Activity / Trespassing"
            crime_conf = 0.62
        else:
            crime_type = "Routine / Baseline Observation"
            crime_conf = 0.55

        ai_visual_summary = (
            f"Surveillance footage ({duration_sec}s, {dominant_scene}) captures up to {max_people} individual(s) "
            f"and {max_weapons} weapon indicator(s) with peak motion intensity {peak_motion:.2f}. "
            f"Sequence classification: {crime_type} ({crime_conf:.0%} confidence)."
        )

        second_by_second_timeline = [
            {
                "time": f"{int(ev['timestamp_sec']) // 60:02d}:{int(ev['timestamp_sec']) % 60:02d}",
                "event": ev["description"],
                "seconds": int(round(ev["timestamp_sec"])),
                "action_label": ev["action_label"],
            }
            for ev in events
        ]

        return {
            "evidence_id": evidence_id,
            "filename": Path(video_path).name,
            "fps": round(fps, 2),
            "total_frames": total_frames or frame_idx,
            "duration_sec": duration_sec,
            "sampled_keyframes": len(events),
            "dominant_scene": dominant_scene,
            "max_people_detected": max_people,
            "max_weapons_detected": max_weapons,
            "peak_motion_intensity": peak_motion,
            "ai_visual_summary": ai_visual_summary,
            "crime_classification": {
                "crime_type": crime_type,
                "confidence": crime_conf,
            },
            "timeline": second_by_second_timeline,
            "events": events,
        }
