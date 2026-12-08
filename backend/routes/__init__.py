"""Flask route blueprints package."""
from routes.upload_routes import upload_bp
from routes.processing_routes import processing_bp
from routes.results_routes import results_bp

__all__ = ["upload_bp", "processing_bp", "results_bp"]
