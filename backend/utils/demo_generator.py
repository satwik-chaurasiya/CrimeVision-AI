"""
Synthetic multimodal demo case asset generator shared by web upload and internal Serverpod worker routes.
"""
import math
import struct
import wave
from typing import Dict, Any, List

import cv2
import numpy as np

from utils.file_handler import get_case_directories


def generate_demo_media_files(case_id: str) -> List[Dict[str, Any]]:
    """Create synthetic surveillance image, CCTV clip, and 911 audio WAV inside the case upload folder."""
    case_upload, _ = get_case_directories(case_id)

    # 1. Synthetic crime scene image (640x480) with two subjects + metallic blade silhouette
    img = np.full((480, 640, 3), 38, dtype=np.uint8)
    cv2.rectangle(img, (0, 340), (640, 480), (55, 55, 65), -1)
    cv2.rectangle(img, (40, 220), (220, 350), (85, 70, 55), -1)
    cv2.rectangle(img, (260, 150), (330, 360), (200, 180, 165), -1)
    cv2.circle(img, (295, 128), 22, (205, 185, 170), -1)
    cv2.rectangle(img, (430, 165), (500, 365), (170, 175, 195), -1)
    cv2.circle(img, (465, 142), 21, (185, 180, 175), -1)
    cv2.rectangle(img, (345, 215), (415, 229), (215, 220, 225), -1)

    img_path = case_upload / "demo_surveillance_frame.jpg"
    cv2.imwrite(str(img_path), img)

    # 2. Synthetic 3-second CCTV clip showing subject movement
    vid_path = case_upload / "demo_cctv_clip.mp4"
    fourcc = cv2.VideoWriter_fourcc(*"mp4v")
    writer = cv2.VideoWriter(str(vid_path), fourcc, 10.0, (480, 360))
    for idx in range(30):
        frame = np.full((360, 480, 3), 42, dtype=np.uint8)
        cv2.rectangle(frame, (0, 260), (480, 360), (62, 62, 70), -1)
        shift = idx * 5
        cv2.rectangle(frame, (80 + shift, 120), (140 + shift, 280), (195, 190, 180), -1)
        cv2.circle(frame, (110 + shift, 100), 18, (200, 195, 185), -1)
        if idx >= 12:
            cv2.rectangle(frame, (145 + shift, 165), (205 + shift, 176), (220, 225, 230), -1)
        writer.write(frame)
    writer.release()

    # 3. Synthetic WAV audio with impulse spikes
    wav_path = case_upload / "demo_witness_audio.wav"
    sr = 16000
    dur = 3.0
    n_samples = int(sr * dur)
    with wave.open(str(wav_path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for i in range(n_samples):
            t = i / sr
            amp = 0.04
            if 0.8 <= t <= 1.2 or 1.9 <= t <= 2.3:
                amp = 0.65
            val = int(max(-32767, min(32767, amp * 32767 * math.sin(2 * math.pi * 440 * t))))
            frames.extend(struct.pack("<h", val))
        wf.writeframes(bytes(frames))

    return [
        {
            "evidence_id": "demoimg001",
            "original_filename": "surveillance_frame.jpg",
            "stored_filename": img_path.name,
            "media_type": "image",
            "file_path": str(img_path),
            "size_bytes": img_path.stat().st_size,
        },
        {
            "evidence_id": "demovid001",
            "original_filename": "cctv_entrance_clip.mp4",
            "stored_filename": vid_path.name,
            "media_type": "video",
            "file_path": str(vid_path),
            "size_bytes": vid_path.stat().st_size,
        },
        {
            "evidence_id": "demoaud001",
            "original_filename": "witness_911_call.wav",
            "stored_filename": wav_path.name,
            "media_type": "audio",
            "file_path": str(wav_path),
            "size_bytes": wav_path.stat().st_size,
        },
    ]


DEMO_WITNESS_TRANSCRIPT = (
    "At 22:14 a suspect entered the store counter holding a knife and threatened the clerk. "
    "The clerk yelled for help, and the suspect grabbed cash and fled toward the street."
)
