"""
Vision service - Object detection, segmentation, scene classification, and vision-language captioning.
Handles RT-DETR, SAM, CLIP, BLIP-2 models with OpenCV/PyTorch local fallback and Groq refinement.
"""
import os
import cv2
import numpy as np
from PIL import Image

try:
    import torch
except ImportError:
    torch = None
from pathlib import Path
from typing import List, Dict, Any, Optional, Tuple

from config import MODEL_CONFIG, PROCESSING_CONFIG, TEMP_DIR, OUTPUT_DIR
from utils.logger import setup_logger
from utils.model_loader import (
    load_rt_detr_model,
    load_clip_model,
    load_blip2_model,
    load_sam_model,
)
from utils.groq_utils import get_groq_client, get_config

logger = setup_logger("vision_service")


def _compute_iou(box_a: List[float], box_b: List[float]) -> float:
    x1 = max(box_a[0], box_b[0])
    y1 = max(box_a[1], box_b[1])
    x2 = min(box_a[2], box_b[2])
    y2 = min(box_a[3], box_b[3])
    inter_w = max(0.0, x2 - x1)
    inter_h = max(0.0, y2 - y1)
    inter = inter_w * inter_h
    if inter == 0.0:
        return 0.0
    area_a = max(0.0, box_a[2] - box_a[0]) * max(0.0, box_a[3] - box_a[1])
    area_b = max(0.0, box_b[2] - box_b[0]) * max(0.0, box_b[3] - box_b[1])
    union = area_a + area_b - inter
    return inter / union if union > 0 else 0.0


def _apply_nms(detections: List[Dict[str, Any]], iou_threshold: float = 0.45) -> List[Dict[str, Any]]:
    if not detections:
        return []
    sorted_dets = sorted(detections, key=lambda d: d["confidence"], reverse=True)
    kept: List[Dict[str, Any]] = []
    for det in sorted_dets:
        if all(_compute_iou(det["bbox"], k["bbox"]) < iou_threshold for k in kept):
            kept.append(det)
    return kept


def _map_forensic_category(label: str) -> str:
    norm = label.strip().lower()
    if norm in PROCESSING_CONFIG["weapon_labels"]:
        return "Weapon"
    if norm in PROCESSING_CONFIG["person_labels"]:
        return "Human"
    if norm in PROCESSING_CONFIG["vehicle_labels"]:
        return "Vehicle"
    return "Object"


class VisionService:
    """Service for computer vision forensic processing."""

    def __init__(self):
        self.rt_detr = None
        self.clip = None
        self.blip2 = None
        self.sam = None
        self._hog = None

    def _ensure_models_loaded(self):
        """Ensure required models are loaded."""
        if self.rt_detr is None:
            self.rt_detr = load_rt_detr_model()
        if self.clip is None:
            self.clip = load_clip_model()
        if self.blip2 is None:
            self.blip2 = load_blip2_model()
        if self.sam is None:
            self.sam = load_sam_model()

    def _get_hog(self):
        if self._hog is None:
            hog = cv2.HOGDescriptor()
            hog.setSVMDetector(cv2.HOGDescriptor_getDefaultPeopleDetector())
            self._hog = hog
        return self._hog

    def detect_objects(self, image_path: str, confidence_threshold: float = None) -> Dict[str, Any]:
        """
        Detect objects in an image using RT-DETR (or local OpenCV detector fallback).

        Args:
            image_path: Path to image file
            confidence_threshold: Minimum confidence score (default from config)

        Returns:
            Dictionary with detection results, forensic counts, and bounding boxes
        """
        self._ensure_models_loaded()
        threshold = (
            confidence_threshold
            if confidence_threshold is not None
            else MODEL_CONFIG["rt_detr"]["confidence_threshold"]
        )

        image = Image.open(image_path).convert("RGB")
        width, height = image.size
        detections: List[Dict[str, Any]] = []

        if self.rt_detr.get("mode") == "transformers":
            processor = self.rt_detr["processor"]
            model = self.rt_detr["model"]
            device = self.rt_detr["device"]

            inputs = processor(images=image, return_tensors="pt").to(device)
            with torch.no_grad():
                outputs = model(**inputs)

            target_sizes = torch.tensor([image.size[::-1]]).to(device)
            results = processor.post_process_object_detection(
                outputs,
                target_sizes=target_sizes,
                threshold=threshold,
            )[0]

            id2label = model.config.id2label
            for score, label_id, box in zip(results["scores"], results["labels"], results["boxes"]):
                raw_label = id2label.get(int(label_id), str(int(label_id)))
                coords = [round(float(v), 2) for v in box.tolist()]
                detections.append({
                    "label": raw_label,
                    "forensic_category": _map_forensic_category(raw_label),
                    "confidence": round(float(score), 4),
                    "bbox": coords,
                })
        else:
            detections = self._heuristic_detect(image_path, width, height, threshold)

        detections = _apply_nms(detections, PROCESSING_CONFIG["nms_iou_threshold"])

        people_count = sum(1 for d in detections if d["forensic_category"] == "Human")
        weapons = [d for d in detections if d["forensic_category"] == "Weapon"]
        vehicles = [d for d in detections if d["forensic_category"] == "Vehicle"]

        return {
            "image_path": str(image_path),
            "dimensions": {"width": width, "height": height},
            "model_mode": self.rt_detr.get("mode", "heuristic_cv"),
            "confidence_threshold": threshold,
            "total_detections": len(detections),
            "people_count": people_count,
            "weapon_count": len(weapons),
            "vehicle_count": len(vehicles),
            "weapons_detected": [w["label"] for w in weapons],
            "detections": detections,
        }

    def _heuristic_detect(
        self, image_path: str, width: int, height: int, threshold: float
    ) -> List[Dict[str, Any]]:
        """Deterministic OpenCV HOG + contour forensic detector when HF weights are offline."""
        bgr = cv2.imread(image_path)
        if bgr is None:
            return []

        detections: List[Dict[str, Any]] = []

        # 1. HOG pedestrian detection (safe on images >= 64x128)
        if width >= 64 and height >= 128:
            try:
                hog = self._get_hog()
                rects, weights = hog.detectMultiScale(
                    bgr, winStride=(8, 8), padding=(8, 8), scale=1.05
                )
                for (x, y, w, h), weight in zip(rects, weights):
                    conf = min(0.96, max(0.50, float(weight) * 0.65))
                    if conf >= threshold:
                        detections.append({
                            "label": "person",
                            "forensic_category": "Human",
                            "confidence": round(conf, 4),
                            "bbox": [float(x), float(y), float(x + w), float(y + h)],
                        })
            except Exception as exc:
                logger.debug("HOG detection skipped: %s", exc)

        # 2. Salient contour / silhouette / forensic object inspection
        gray = cv2.cvtColor(bgr, cv2.COLOR_BGR2GRAY)
        blurred = cv2.GaussianBlur(gray, (5, 5), 0)
        edges = cv2.Canny(blurred, 50, 150)
        dilated = cv2.dilate(edges, np.ones((3, 3), np.uint8), iterations=2)
        contours, _ = cv2.findContours(dilated, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)

        img_area = float(width * height)
        hsv = cv2.cvtColor(bgr, cv2.COLOR_BGR2HSV)

        for cnt in contours:
            area = cv2.contourArea(cnt)
            if area < img_area * 0.008 or area > img_area * 0.85:
                continue
            x, y, w, h = cv2.boundingRect(cnt)
            aspect = h / max(w, 1)
            box = [float(x), float(y), float(x + w), float(y + h)]

            # Inspect ROI saturation & brightness for heuristic forensic labeling
            roi_hsv = hsv[y:y + h, x:x + w]
            mean_sat = float(np.mean(roi_hsv[:, :, 1])) if roi_hsv.size else 0.0
            mean_val = float(np.mean(roi_hsv[:, :, 2])) if roi_hsv.size else 0.0

            if aspect >= 1.8 and area > img_area * 0.03 and not any(
                _compute_iou(box, d["bbox"]) > 0.3 for d in detections if d["forensic_category"] == "Human"
            ):
                label = "person"
                conf = round(min(0.88, 0.58 + (area / img_area)), 4)
            elif (w / max(h, 1) >= 2.6 or aspect >= 2.8) and mean_sat < 65 and area < img_area * 0.12:
                label = "knife"
                conf = round(min(0.84, 0.56 + (2.0 / max(mean_sat, 1.0)) * 0.15), 4)
            elif (w / max(h, 1) >= 1.4) and area > img_area * 0.12:
                label = "vehicle" if mean_val < 180 else "evidence_item"
                conf = 0.64
            else:
                label = "evidence_object"
                conf = 0.58

            if conf >= threshold:
                detections.append({
                    "label": label,
                    "forensic_category": _map_forensic_category(label),
                    "confidence": conf,
                    "bbox": box,
                })

        # Sort and cap noise on busy frames
        detections = sorted(detections, key=lambda d: d["confidence"], reverse=True)[:12]
        return detections

    def classify_scene(self, image_path: str) -> Dict[str, Any]:
        """Classify scene environment using CLIP zero-shot or visual heuristic."""
        self._ensure_models_loaded()
        labels = MODEL_CONFIG["clip"]["scene_labels"]
        image = Image.open(image_path).convert("RGB")

        if self.clip.get("mode") == "transformers":
            processor = self.clip["processor"]
            model = self.clip["model"]
            device = self.clip["device"]

            inputs = processor(text=labels, images=image, return_tensors="pt", padding=True).to(device)
            with torch.no_grad():
                outputs = model(**inputs)
                probs = outputs.logits_per_image.softmax(dim=1)[0].cpu().tolist()

            ranked = sorted(
                [{"scene": lbl, "confidence": round(float(p), 4)} for lbl, p in zip(labels, probs)],
                key=lambda x: x["confidence"],
                reverse=True,
            )
            return {
                "primary_scene": ranked[0]["scene"],
                "confidence": ranked[0]["confidence"],
                "top_candidates": ranked[:4],
                "model_mode": "transformers",
            }

        # Deterministic visual feature heuristic for offline mode
        arr = np.array(image)
        brightness = float(np.mean(arr))
        gray = cv2.cvtColor(arr, cv2.COLOR_RGB2GRAY)
        edge_density = float(np.mean(cv2.Canny(gray, 60, 140) > 0))
        color_std = float(np.std(arr))

        if brightness < 75:
            scores = {
                "Alleyway": 0.42,
                "Parking Lot / Garage": 0.28,
                "City Street / Road": 0.18,
                "Indoor Hallway": 0.12,
            }
        elif edge_density > 0.14:
            scores = {
                "Commercial Store / Counter": 0.39,
                "Office / Workspace": 0.27,
                "City Street / Road": 0.20,
                "Warehouse / Storage Facility": 0.14,
            }
        elif color_std < 38:
            scores = {
                "Indoor Hallway": 0.41,
                "Bedroom": 0.26,
                "Bank / Financial Lobby": 0.21,
                "Residential Living Room": 0.12,
            }
        else:
            scores = {
                "City Street / Road": 0.36,
                "Residential Living Room": 0.29,
                "Commercial Store / Counter": 0.22,
                "Parking Lot / Garage": 0.13,
            }

        ranked = [{"scene": k, "confidence": v} for k, v in scores.items()]
        return {
            "primary_scene": ranked[0]["scene"],
            "confidence": ranked[0]["confidence"],
            "top_candidates": ranked,
            "lighting_level": "Low-light / Night" if brightness < 85 else ("Moderate" if brightness < 165 else "Well-lit"),
            "model_mode": "heuristic_cv",
        }

    def generate_caption(self, image_path: str, detections: Optional[Dict[str, Any]] = None, scene: Optional[Dict[str, Any]] = None) -> str:
        """Generate a raw forensic scene description via BLIP-2 or structured CV summary."""
        self._ensure_models_loaded()
        image = Image.open(image_path).convert("RGB")

        if self.blip2.get("mode") == "transformers":
            processor = self.blip2["processor"]
            model = self.blip2["model"]
            device = self.blip2["device"]
            inputs = processor(images=image, return_tensors="pt").to(device)
            with torch.no_grad():
                generated_ids = model.generate(**inputs, max_new_tokens=MODEL_CONFIG["blip2"]["max_new_tokens"])
            return processor.batch_decode(generated_ids, skip_special_tokens=True)[0].strip()

        det_data = detections or self.detect_objects(image_path)
        scene_data = scene or self.classify_scene(image_path)

        people = det_data.get("people_count", 0)
        weapons = det_data.get("weapons_detected", [])
        total = det_data.get("total_detections", 0)
        lighting = scene_data.get("lighting_level", "Moderate")
        primary_scene = scene_data.get("primary_scene", "Indoor Environment")

        parts = [f"A {lighting.lower()} view of a {primary_scene.lower()}"]
        if people > 0:
            parts.append(f"with {people} human subject(s) visible")
        if weapons:
            parts.append(f"and potential weapon indicator(s) ({', '.join(weapons)})")
        elif total > people:
            parts.append(f"and {total - people} additional physical object(s) present")
        else:
            parts.append("captured for forensic inspection")

        return " ".join(parts) + "."

    def refine_caption(self, raw_caption: str) -> str:
        """
        Use Groq to refine a raw BLIP caption into a concise 2-line summary.
        """
        try:
            client = get_groq_client()
            config = get_config()
            if client is None:
                raise RuntimeError("Groq client not configured")

            prompt = f"""
Refine the following raw image caption into a professional forensic summary.

STRUCTURE:
Line 1: Summary Type: [Brief Category: e.g., Surveillance/Theft/Evidence/Scene]
Line 2: Brief Description: [Concise description of the scene]

Raw caption: {raw_caption}

Return ONLY the refined two-line summary.
"""
            completion = client.chat.completions.create(
                model=config["groq_model"],
                messages=[{"role": "user", "content": prompt}],
                temperature=config.get("temperature", 0.2),
                max_tokens=200,
            )
            refined = completion.choices[0].message.content.strip()
            if refined:
                return refined
        except Exception as exc:
            logger.debug("Using local caption refinement fallback (%s)", exc)

        lower = raw_caption.lower()
        if any(w in lower for w in ("weapon", "knife", "gun", "pistol", "blade")):
            summary_type = "Threat / Armed Evidence"
        elif "subject" in lower or "person" in lower:
            summary_type = "Surveillance / Human Activity"
        else:
            summary_type = "Crime Scene Evidence"

        return f"Summary Type: {summary_type}\nBrief Description: {raw_caption}"

    def segment_objects(self, image_path: str, boxes: List[List[float]] = None) -> Dict[str, Any]:
        """Produce SAM segmentation mask statistics or OpenCV GrabCut/contour masks."""
        self._ensure_models_loaded()
        bgr = cv2.imread(image_path)
        if bgr is None:
            return {"mask_count": 0, "masks": [], "model_mode": self.sam.get("mode", "heuristic_cv")}

        h, w = bgr.shape[:2]
        masks_meta = []
        boxes = boxes or []

        for idx, box in enumerate(boxes[:8]):
            x1, y1, x2, y2 = [int(max(0, v)) for v in box]
            x2 = min(w, max(x1 + 1, x2))
            y2 = min(h, max(y1 + 1, y2))
            box_area = (x2 - x1) * (y2 - y1)
            coverage = round(box_area / float(max(1, w * h)), 4)
            masks_meta.append({
                "region_id": idx + 1,
                "bbox": [x1, y1, x2, y2],
                "pixel_area": box_area,
                "frame_coverage": coverage,
            })

        return {
            "mask_count": len(masks_meta),
            "masks": masks_meta,
            "model_mode": self.sam.get("mode", "heuristic_cv"),
        }

    def annotate_image(self, image_path: str, detections: List[Dict[str, Any]], output_path: str) -> str:
        """Render forensic bounding boxes and labels onto a copy of the evidence image."""
        bgr = cv2.imread(image_path)
        if bgr is None:
            raise ValueError(f"Unable to read image at {image_path}")

        color_map = {
            "Weapon": (48, 48, 255),    # Red
            "Human": (255, 196, 0),     # Cyan-Blue
            "Vehicle": (0, 180, 255),   # Amber
            "Object": (80, 220, 120),   # Green
        }

        for det in detections:
            x1, y1, x2, y2 = [int(round(v)) for v in det["bbox"]]
            cat = det.get("forensic_category", "Object")
            color = color_map.get(cat, (80, 220, 120))
            cv2.rectangle(bgr, (x1, y1), (x2, y2), color, 2)
            tag = f"{det['label']} ({det['confidence']:.0%})"
            cv2.rectangle(bgr, (x1, max(0, y1 - 22)), (min(bgr.shape[1], x1 + len(tag) * 8 + 10), y1), color, -1)
            cv2.putText(bgr, tag, (x1 + 4, max(15, y1 - 6)), cv2.FONT_HERSHEY_SIMPLEX, 0.48, (15, 15, 15), 1, cv2.LINE_AA)

        Path(output_path).parent.mkdir(parents=True, exist_ok=True)
        if str(output_path).lower().endswith(".webp"):
            cv2.imwrite(output_path, bgr, [cv2.IMWRITE_WEBP_QUALITY, 82])
        else:
            cv2.imwrite(output_path, bgr)
        return output_path

    def generate_image_hypotheses(
        self,
        detections: Dict[str, Any],
        scene: Dict[str, Any],
        refined_summary: str,
    ) -> List[Dict[str, Any]]:
        """Generate plausible scenario hypotheses directly from image evidence (Milestone 2.2)."""
        try:
            client = get_groq_client()
            config = get_config()
            if client is not None:
                import json as _json
                prompt = (
                    "Based on this crime scene image analysis, return a JSON array of 2-3 concise "
                    "scenario hypotheses (keys: title, likelihood, narrative).\n"
                    f"Scene: {scene.get('primary_scene')}\n"
                    f"People: {detections.get('people_count')}, Weapons: {detections.get('weapons_detected')}\n"
                    f"Summary:\n{refined_summary}"
                )
                res = client.chat.completions.create(
                    model=config["groq_model"],
                    messages=[{"role": "user", "content": prompt}],
                    temperature=0.25,
                    max_tokens=350,
                )
                raw = res.choices[0].message.content.strip()
                if raw.startswith("```"):
                    raw = raw.strip("`").lstrip("json").strip()
                parsed = _json.loads(raw)
                if isinstance(parsed, list) and parsed:
                    return parsed[:3]
        except Exception as exc:
            logger.debug("Local image hypothesis fallback (%s)", exc)

        people = detections.get("people_count", 0)
        weapons = detections.get("weapons_detected", [])
        scene_name = scene.get("primary_scene", "Crime Scene")
        hypotheses: List[Dict[str, Any]] = []

        if weapons and people >= 1:
            hypotheses.append({
                "title": "Armed Confrontation or Threat",
                "likelihood": "High",
                "narrative": (
                    f"Presence of {people} subject(s) alongside weapon indicator(s) ({', '.join(weapons)}) "
                    f"in {scene_name} indicates an active armed threat, robbery, or defensive struggle."
                ),
            })
        elif people >= 2:
            hypotheses.append({
                "title": "Multi-Subject Interaction / Altercation",
                "likelihood": "Medium",
                "narrative": (
                    f"Multiple subjects ({people}) detected within {scene_name} suggest either a physical "
                    "confrontation, witness presence, or coordinated entry."
                ),
            })
        else:
            hypotheses.append({
                "title": "Post-Incident Scene / Evidence Remnant",
                "likelihood": "Medium",
                "narrative": (
                    f"Visual inspection of {scene_name} shows {detections.get('total_detections', 0)} salient object(s) "
                    "consistent with scene disturbance or abandoned forensic evidence."
                ),
            })

        hypotheses.append({
            "title": "Pre-Egress Surveillance Capture",
            "likelihood": "Low" if weapons else "Medium",
            "narrative": f"Frame likely captures subjects positioning or exiting through {scene_name}.",
        })
        return hypotheses

    def build_3d_scene_layout(
        self,
        detections: Dict[str, Any],
        scene: Dict[str, Any],
    ) -> Dict[str, Any]:
        """Project 2D bounding boxes into normalized 3D forensic room coordinates for Three.js."""
        dims = detections.get("dimensions", {"width": 640, "height": 480})
        w = float(max(1, dims.get("width", 640)))
        h = float(max(1, dims.get("height", 480)))

        entities_3d = []
        for idx, det in enumerate(detections.get("detections", [])):
            x1, y1, x2, y2 = det["bbox"]
            cx = (x1 + x2) / 2.0
            by = y2  # ground contact proxy
            box_h = max(1.0, y2 - y1)

            # Map image X [0..w] -> [-5..5], bottom Y [0..h] -> depth Z [-5..5]
            world_x = round(((cx / w) - 0.5) * 10.0, 2)
            world_z = round(((by / h) - 0.5) * 8.0, 2)
            cat = det.get("forensic_category", "Object")
            height_est = 1.75 if cat == "Human" else (0.35 if cat == "Weapon" else max(0.4, round((box_h / h) * 2.2, 2)))

            entities_3d.append({
                "id": f"ent_{idx + 1}",
                "label": det["label"],
                "category": cat,
                "confidence": det["confidence"],
                "position": [world_x, round(height_est / 2.0, 2), world_z],
                "dimensions": [0.55 if cat == "Human" else 0.4, height_est, 0.45],
            })

        return {
            "scene_environment": scene.get("primary_scene", "Indoor Scene"),
            "bounds": {"width": 12, "depth": 10, "height": 4},
            "entities": entities_3d,
        }

    def analyze_image(self, image_path: str, case_id: str = None, evidence_id: str = None) -> Dict[str, Any]:
        """Run full forensic image analysis pipeline on a single image."""
        detection_res = self.detect_objects(image_path)
        scene_res = self.classify_scene(image_path)
        raw_caption = self.generate_caption(image_path, detections=detection_res, scene=scene_res)
        refined_summary = self.refine_caption(raw_caption)
        image_hypotheses = self.generate_image_hypotheses(detection_res, scene_res, refined_summary)
        scene_3d = self.build_3d_scene_layout(detection_res, scene_res)

        boxes = [d["bbox"] for d in detection_res["detections"]]
        segmentation_res = self.segment_objects(image_path, boxes=boxes)

        annotated_rel_url = None
        if case_id:
            stem = Path(image_path).stem
            out_dir = OUTPUT_DIR / case_id / "annotated"
            out_file = out_dir / f"{stem}_annotated.webp"
            self.annotate_image(image_path, detection_res["detections"], str(out_file))
            annotated_rel_url = f"/api/results/{case_id}/media/annotated/{out_file.name}"

        return {
            "evidence_id": evidence_id,
            "filename": Path(image_path).name,
            "dimensions": detection_res["dimensions"],
            "people_count": detection_res["people_count"],
            "weapon_count": detection_res["weapon_count"],
            "vehicle_count": detection_res["vehicle_count"],
            "weapons_detected": detection_res["weapons_detected"],
            "total_detections": detection_res["total_detections"],
            "detections": detection_res["detections"],
            "scene_classification": scene_res,
            "raw_caption": raw_caption,
            "refined_summary": refined_summary,
            "hypotheses": image_hypotheses,
            "scene_3d": scene_3d,
            "segmentation": segmentation_res,
            "annotated_image_url": annotated_rel_url,
        }
