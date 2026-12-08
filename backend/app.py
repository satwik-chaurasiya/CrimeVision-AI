"""
Main Flask Application for Crime Scene Reconstruction System
"""
import os
# Deep Environment Fix - Must be set BEFORE any other imports to prevent protobuf/tensorflow conflicts
os.environ['PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION'] = 'python'
os.environ['USE_TF'] = 'NO'
os.environ['USE_TORCH'] = 'YES'
os.environ['TF_CPP_MIN_LOG_LEVEL'] = '3'
os.environ['TF_ENABLE_ONEDNN_OPTS'] = '0'

from pathlib import Path
from flask import Flask, jsonify, send_from_directory
from flask_cors import CORS
from config import API_CONFIG, MODEL_CONFIG
from models.database import init_db
from routes import upload_bp, processing_bp, results_bp
from audio_module.api import audio_analysis_bp
from video_module.api import video_analysis_bp
from routes.chat_routes import chat_bp
from utils.logger import setup_logger, app_logger
from utils.model_loader import preload_models


def create_app() -> Flask:
    """Create and configure the CrimeVision AI Flask application."""
    app = Flask(__name__)
    app.config["MAX_CONTENT_LENGTH"] = API_CONFIG["max_content_length"]
    CORS(app, resources={r"/api/*": {"origins": API_CONFIG["cors_origins"]}})

    init_db()

    app.register_blueprint(upload_bp)
    app.register_blueprint(processing_bp)
    app.register_blueprint(results_bp)
    app.register_blueprint(audio_analysis_bp)
    app.register_blueprint(video_analysis_bp)
    app.register_blueprint(chat_bp)

    if MODEL_CONFIG.get("preload"):
        preload_models()

    dist_dir = Path(API_CONFIG["frontend_dist_dir"])
    serve_spa = API_CONFIG.get("serve_frontend") and dist_dir.is_dir()

    def _api_info_payload():
        return {
            "service": "CrimeVision AI - Intelligent Multimodal Forensic Analysis Platform",
            "version": "1.0.0",
            "status": "operational",
            "endpoints": {
                "health": "/api/health",
                "cases": "/api/upload/cases",
                "upload": "/api/upload/evidence",
                "demo": "/api/upload/demo",
                "process_case": "/api/process/case/<case_id>",
                "results": "/api/results/<case_id>",
                "pdf_report": "/api/results/<case_id>/report/pdf",
                "chat": "/api/chat/<case_id>",
            },
        }

    @app.route("/api", methods=["GET"])
    def api_root():
        return jsonify(_api_info_payload()), 200

    @app.route("/api/health", methods=["GET"])
    def health():
        return jsonify({
            "status": "healthy",
            "model_mode": MODEL_CONFIG.get("mode", "auto"),
        }), 200

    @app.route("/", defaults={"path": ""}, methods=["GET"])
    @app.route("/<path:path>", methods=["GET"])
    def index(path: str):
        if serve_spa:
            candidate = (dist_dir / path).resolve() if path else None
            if candidate and str(candidate).startswith(str(dist_dir.resolve())) and candidate.is_file():
                return send_from_directory(str(dist_dir), path)
            return send_from_directory(str(dist_dir), "index.html")
        return jsonify(_api_info_payload()), 200

    app_logger.info("CrimeVision AI Flask application initialized")
    return app


app = create_app()

if __name__ == "__main__":
    app.run(
        host=API_CONFIG["host"],
        port=API_CONFIG["port"],
        debug=API_CONFIG["debug"],
    )
