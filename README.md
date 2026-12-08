# CrimeVision AI – Intelligent Multimodal Forensic Analysis Platform

CrimeVision AI is an end-to-end forensic intelligence system that integrates **image, video, and audio evidence** to detect people, weapons, and objects, analyze actions, transcribe witness audio, construct a unified chronological forensic timeline, classify incidents, generate plausible scenario hypotheses, support persistent natural-language forensic chat, and export professional PDF intelligence reports.

## Architecture

- **Backend (`backend/`)**: Flask REST API (`app.py`) with modular blueprints:
  - `routes/upload_routes.py` (`/api/upload`): Case management, multimodal evidence upload, and synthetic demo case generator.
  - `routes/processing_routes.py` (`/api/process`): Orchestrates image, video, audio, and multimodal fusion pipelines.
  - `routes/results_routes.py` (`/api/results`): Case bundles, unified timelines, annotated evidence media serving, and ReportLab + Matplotlib PDF report export.
  - `routes/chat_routes.py` (`/api/chat`): Persistent SQLite-backed AI forensic chat grounded in case evidence.
  - `services/vision_service.py`: Object detection (RT-DETR + local OpenCV/HOG fallback), zero-shot scene classification (CLIP + visual heuristic fallback), image captioning (BLIP-2 / BLIP / GIT / Florence alternatives), SAM segmentation metadata, image scenario hypotheses, 3D spatial layout mapping, and Groq caption refinement.
  - `audio_module/`: Whisper transcription + acoustic RMS energy profiling, spike detection, structured audio event timelines, and NLP forensic entity extraction.
  - `video_module/`: OpenCV keyframe extraction, optical motion/action detection, second-by-second timelines, and per-video crime classification.
  - `services/fusion_service.py`: Cross-modal timeline fusion, Groq-backed crime classification & reasoning, scenario hypothesis generation, and 3D scene reconstruction aggregation.
- **Frontend (`frontend/`)**: React + Vite + **Three.js** dark-mode forensic command dashboard featuring Case & Evidence Intake, Intelligence Overview, Unified Chronological Timeline, Image/Video/Audio Forensics views, interactive **3D Crime Scene Reconstruction**, Persistent Forensic Chat, and one-click PDF export.

## Quick Start

### Option A: Local Development (Windows / macOS / Linux)

#### 1. Backend Setup
```bash
cd backend
python -m venv .venv
# Windows PowerShell: .venv\Scripts\Activate.ps1
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

By default, `CRIMEVISION_MODEL_MODE=auto` enables fast local computer-vision and acoustic execution out of the box without waiting for multi-GB model downloads. Set `CRIMEVISION_MODEL_MODE=full` and configure `GROQ_API_KEY` in `.env` (see `.env.example`) to enable HuggingFace RT-DETR/CLIP/BLIP-2/GIT/Florence/SAM weights, OpenAI Whisper, and Groq LLM reasoning.

#### 2. Frontend Setup
```bash
cd frontend
npm install
npm run dev
```
Or on Windows PowerShell, run `.\start.ps1` from the repository root. Open `http://localhost:5173`, click **Demo Case** (or create a case and upload your own images, video, and audio), and explore the reconstructed timeline, 3D scene viewer, classifications, forensic chat, and PDF report.

### Option B: Deploy to Render (One-Click Blueprint or Web Service)
The repository is preconfigured for Render using [render.yaml](render.yaml), the multi-stage root [Dockerfile](Dockerfile), and [backend/requirements-render.txt](backend/requirements-render.txt) (which uses `opencv-python-headless` and `gunicorn` to fit cleanly inside Render's Free tier memory/build limits while serving both the Flask API and the built React + Three.js dashboard from one URL).

1. Push this repository to GitHub.
2. In the [Render Dashboard](https://dashboard.render.com/), click **New +** -> **Blueprint**, and select your `CrimeVision-AI` repository (Render automatically reads `render.yaml`).
3. Optionally enter your `GROQ_API_KEY` when prompted (leave blank to use the built-in local forensic reasoning engine).
4. Click **Apply** — Render will build the React + Three.js bundle and start Gunicorn on `$PORT`, passing health checks at `/api/health`.

*(Alternatively, if deploying via Render's native Python runtime instead of Docker, use `./build.sh` as the Build Command and `cd backend && SERVE_FRONTEND=true gunicorn --bind 0.0.0.0:$PORT --workers 1 --threads 4 --timeout 120 app:app` as the Start Command.)*

### Option C: Docker Compose Deployment (Local Containers)
```bash
docker compose up --build
```

### 3. Run Backend Tests
```bash
cd backend
pytest -v
```
