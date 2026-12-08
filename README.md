# CrimeVision AI – Intelligent Multimodal Forensic Analysis Platform

CrimeVision AI is an end-to-end forensic intelligence system that integrates **image, video, and audio evidence** to detect people, weapons, and objects, analyze actions, transcribe witness audio, construct a unified chronological forensic timeline, classify incidents, generate plausible scenario hypotheses, support persistent natural-language forensic chat, and export professional PDF intelligence reports.

## Architecture

- **Backend (`backend/`)**: Flask REST API (`app.py`) with modular blueprints:
  - `routes/upload_routes.py` (`/api/upload`): Case management, multimodal evidence upload, and synthetic demo case generator.
  - `routes/processing_routes.py` (`/api/process`): Orchestrates image, video, audio, and multimodal fusion pipelines.
  - `routes/results_routes.py` (`/api/results`): Case bundles, unified timelines, annotated evidence media serving, and ReportLab + Matplotlib PDF report export.
  - `routes/chat_routes.py` (`/api/chat`): Persistent SQLite-backed AI forensic chat grounded in case evidence.
  - `services/vision_service.py`: Object detection (RT-DETR + local OpenCV/HOG fallback), zero-shot scene classification (CLIP + visual heuristic fallback), BLIP-2 captioning, SAM segmentation metadata, and Groq caption refinement.
  - `audio_module/`: Whisper transcription + acoustic RMS energy profiling, spike detection, and NLP forensic entity extraction.
  - `video_module/`: OpenCV keyframe extraction, optical motion/action detection, and per-frame tracking timeline.
  - `services/fusion_service.py`: Cross-modal timeline fusion, crime classification probabilities, and scenario hypothesis generation.
- **Frontend (`frontend/`)**: React + Vite dark-mode forensic command dashboard featuring Case & Evidence Intake, Intelligence Overview, Unified Chronological Timeline, Image/Video/Audio Forensics views, Persistent Forensic Chat, and one-click PDF export.

## Quick Start

### 1. Backend Setup
```bash
cd backend
python -m venv .venv
# Windows PowerShell: .venv\Scripts\Activate.ps1
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

By default, `CRIMEVISION_MODEL_MODE=auto` enables fast local computer-vision and acoustic execution out of the box without waiting for multi-GB model downloads. Set `CRIMEVISION_MODEL_MODE=full` and configure `GROQ_API_KEY` in `.env` (see `.env.example`) to enable HuggingFace RT-DETR/CLIP/BLIP-2/SAM weights, OpenAI Whisper, and Groq LLM reasoning.

### 2. Frontend Setup
```bash
cd frontend
npm install
npm run dev
```
Open `http://localhost:5173`, click **Demo Case** (or create a case and upload your own images, video, and audio), and explore the reconstructed timeline, classifications, forensic chat, and PDF report.

### 3. Run Backend Tests
```bash
cd backend
pytest -v
```
