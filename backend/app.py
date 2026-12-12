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

import html
import json
import re
from pathlib import Path
from flask import Flask, Response, abort, jsonify, redirect, request, send_from_directory
from flask_cors import CORS
from flask_limiter import Limiter
from flask_limiter.util import get_remote_address
from config import API_CONFIG, MODEL_CONFIG, SECURITY_CONFIG, validate_production_env
from models.database import init_db
from routes import upload_bp, processing_bp, results_bp
from audio_module.api import audio_analysis_bp
from video_module.api import video_analysis_bp
from routes.chat_routes import chat_bp
from routes.contact_routes import contact_bp
from routes.auth_routes import auth_bp
from routes.internal_routes import internal_bp
from utils.logger import setup_logger, app_logger
from utils.model_loader import preload_models


ROUTE_SEO_META = {
    "": {
        "title": "CrimeVision AI — Multimodal Forensic Analysis Platform",
        "description": "Reconstruct crime scenes from images, CCTV video, and witness audio into unified timelines, 3D views, and forensic PDF reports.",
        "h1": "CrimeVision AI — Multimodal Forensic Analysis Platform",
        "breadcrumb": "Home",
    },
    "overview": {
        "title": "Intelligence Overview — CrimeVision AI",
        "description": "View multimodal crime classification probabilities, cross-modal consistency audits, and AI scenario reconstruction hypotheses.",
        "h1": "Multimodal Forensic Intelligence Overview",
        "breadcrumb": "Intelligence Overview",
    },
    "timeline": {
        "title": "Unified Chronological Timeline — CrimeVision AI",
        "description": "Inspect second-by-second synchronized forensic timelines fusing visual detections, video actions, and witness audio timestamps.",
        "h1": "Unified Chronological Forensic Timeline",
        "breadcrumb": "Unified Timeline",
    },
    "images": {
        "title": "Image Forensics & Object Detection — CrimeVision AI",
        "description": "Detect people, weapons, and scene context from crime scene imagery with annotated bounding boxes and scenario hypotheses.",
        "h1": "Image Forensics & Scene Detection",
        "breadcrumb": "Image Forensics",
    },
    "video": {
        "title": "Video Event & Action Analysis — CrimeVision AI",
        "description": "Analyze CCTV footage second-by-second with motion intensity tracking, action labeling, and automated crime classification.",
        "h1": "Video Event & Action Timeline",
        "breadcrumb": "Video Events",
    },
    "audio": {
        "title": "Multilingual Audio & Witness Forensics — CrimeVision AI",
        "description": "Transcribe and translate witness audio across English, Hindi, Telugu, and French with Who/Where/When intelligence extraction.",
        "h1": "Audio Forensics & Witness Statements",
        "breadcrumb": "Audio & Witness",
    },
    "scene3d": {
        "title": "3D Crime Scene Reconstruction — CrimeVision AI",
        "description": "Explore interactive Three.js 3D spatial layouts of detected subjects, weapon indicators, and suspect motion trajectories.",
        "h1": "Interactive 3D Crime Scene Reconstruction",
        "breadcrumb": "3D Reconstruction",
    },
    "privacy": {
        "title": "Privacy Policy — CrimeVision AI",
        "description": "Learn how CrimeVision AI processes, stores, and protects uploaded forensic media, case records, and LLM chat queries.",
        "h1": "Privacy Policy",
        "breadcrumb": "Privacy Policy",
    },
    "contact": {
        "title": "Contact Us — CrimeVision AI",
        "description": "Contact the CrimeVision AI engineering and forensic support team for inquiries, enterprise deployments, or feedback.",
        "h1": "Contact CrimeVision AI",
        "breadcrumb": "Contact",
    },
}

LEGACY_REDIRECTS = {
    "/home": "/",
    "/index.html": "/",
    "/privacy-policy": "/privacy",
    "/contact-us": "/contact",
    "/support": "/contact",
}


def _render_ssr_page(index_html: str, route_key: str, base_url: str, is_404: bool = False) -> str:
    """Inject route-specific SEO tags, safe JSON-LD schema, and SSR fallback HTML into index.html."""
    clean_base = base_url.rstrip("/")
    if is_404:
        meta = {
            "title": "404 Page Not Found — CrimeVision AI",
            "description": "The requested CrimeVision AI page could not be found.",
            "h1": "404 — Page Not Found",
            "breadcrumb": "Not Found",
        }
        canonical_url = f"{clean_base}/404"
        robots_tag = '<meta name="robots" content="noindex, nofollow" />'
    else:
        meta = ROUTE_SEO_META[route_key]
        canonical_path = f"/{route_key}" if route_key else "/"
        canonical_url = f"{clean_base}{canonical_path}"
        robots_tag = '<meta name="robots" content="index, follow" />'

    title_esc = html.escape(meta["title"])
    desc_esc = html.escape(meta["description"])
    h1_esc = html.escape(meta["h1"])
    og_image = f"{clean_base}/og-cover.png"

    breadcrumb_items = [{"@type": "ListItem", "position": 1, "name": "Home", "item": f"{clean_base}/"}]
    if route_key and not is_404:
        breadcrumb_items.append({"@type": "ListItem", "position": 2, "name": meta["breadcrumb"], "item": canonical_url})

    ld_graph = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "Organization",
                "name": "CrimeVision AI",
                "url": f"{clean_base}/",
                "logo": f"{clean_base}/logo.png",
            },
            {
                "@type": "BreadcrumbList",
                "itemListElement": breadcrumb_items,
            },
        ],
    }
    safe_ld_json = json.dumps(ld_graph).replace("</", "<\\/")

    extra_head = [
        robots_tag,
        f'<link rel="canonical" href="{html.escape(canonical_url)}" />',
        f'<meta name="description" content="{desc_esc}" />',
        f'<meta property="og:type" content="website" />',
        f'<meta property="og:site_name" content="CrimeVision AI" />',
        f'<meta property="og:title" content="{title_esc}" />',
        f'<meta property="og:description" content="{desc_esc}" />',
        f'<meta property="og:url" content="{html.escape(canonical_url)}" />',
        f'<meta property="og:image" content="{html.escape(og_image)}" />',
        f'<meta name="twitter:card" content="summary_large_image" />',
        f'<meta name="twitter:image" content="{html.escape(og_image)}" />',
        f'<script type="application/ld+json">{safe_ld_json}</script>',
    ]

    gsc_token = os.getenv("GSC_VERIFICATION_TOKEN", "").strip()
    if gsc_token:
        extra_head.append(f'<meta name="google-site-verification" content="{html.escape(gsc_token)}" />')

    ga_id = os.getenv("GA_MEASUREMENT_ID", "").strip()
    if ga_id:
        ga_esc = html.escape(ga_id)
        extra_head.append(
            f'<script async src="https://www.googletagmanager.com/gtag/js?id={ga_esc}"></script>'
            f"<script>window.dataLayer=window.dataLayer||[];function gtag(){{dataLayer.push(arguments);}}"
            f"gtag('js',new Date());gtag('config','{ga_esc}');</script>"
        )

    out = re.sub(r"<title>.*?</title>", f"<title>{title_esc}</title>", index_html, count=1, flags=re.DOTALL)
    out = re.sub(r'<!-- SEO_START -->.*?<!-- SEO_END -->', "", out, flags=re.DOTALL)
    out = out.replace("</head>", "\n    ".join(extra_head) + "\n  </head>", 1)

    ssr_shell = (
        '<div id="root">'
        f'<main data-ssr="true" style="font-family:sans-serif;padding:2rem;background:#090d16;color:#f1f5f9">'
        f'<h1>{h1_esc}</h1>'
        f'<p>{desc_esc}</p>'
        '<nav aria-label="Primary">'
        '<a href="/overview">Overview</a> | '
        '<a href="/timeline">Timeline</a> | '
        '<a href="/images">Image Forensics</a> | '
        '<a href="/video">Video Events</a> | '
        '<a href="/audio">Audio &amp; Witness</a> | '
        '<a href="/scene3d">3D Reconstruction</a> | '
        '<a href="/privacy">Privacy Policy</a> | '
        '<a href="/contact">Contact</a>'
        '</nav>'
        '</main>'
        '</div>'
    )
    out = out.replace('<div id="root"></div>', ssr_shell, 1)
    return out


def create_app() -> Flask:
    """Create and configure the CrimeVision AI Flask application with security controls."""
    validate_production_env()

    app = Flask(__name__)
    app.secret_key = SECURITY_CONFIG["flask_secret_key"]
    app.config["MAX_CONTENT_LENGTH"] = API_CONFIG["max_content_length"]
    app.config["RATELIMIT_ENABLED"] = os.getenv("RATELIMIT_ENABLED", "true").lower() in ("true", "1", "yes")

    CORS(
        app,
        resources={
            r"/api/*": {
                "origins": API_CONFIG["cors_origins"],
                "methods": ["GET", "POST", "DELETE", "OPTIONS"],
                "allow_headers": ["Content-Type", "Authorization", "X-Admin-Token"],
                "supports_credentials": True,
            }
        },
    )

    limiter = Limiter(
        get_remote_address,
        app=app,
        default_limits=[os.getenv("RATE_LIMIT_DEFAULT", "120 per minute")],
        storage_uri=os.getenv("REDIS_URL", "memory://"),
    )

    # Enforce stricter rate limits on auth, contact, AI chat, and heavy processing blueprints
    limiter.limit(os.getenv("RATE_LIMIT_AUTH", "25 per minute"))(auth_bp)
    limiter.limit(os.getenv("RATE_LIMIT_CONTACT", "10 per minute"))(contact_bp)
    limiter.limit(os.getenv("RATE_LIMIT_PROCESS", "20 per minute"))(processing_bp)
    limiter.limit(os.getenv("RATE_LIMIT_CHAT", "40 per minute"))(chat_bp)
    limiter.limit(os.getenv("RATE_LIMIT_INTERNAL", "600 per minute"))(internal_bp)

    init_db()

    app.register_blueprint(auth_bp)
    app.register_blueprint(upload_bp)
    app.register_blueprint(processing_bp)
    app.register_blueprint(results_bp)
    app.register_blueprint(audio_analysis_bp)
    app.register_blueprint(video_analysis_bp)
    app.register_blueprint(chat_bp)
    app.register_blueprint(contact_bp)
    app.register_blueprint(internal_bp)

    if MODEL_CONFIG.get("preload"):
        preload_models()

    dist_dir = Path(API_CONFIG["frontend_dist_dir"])
    serve_spa = API_CONFIG.get("serve_frontend") and dist_dir.is_dir()

    @app.before_request
    def security_preflight():
        # Block hidden/dot files (.env, .git, .htaccess) and backend source/DB files
        parts = [p for p in request.path.split("/") if p]
        if any(p.startswith(".") for p in parts) or request.path.lower().endswith((".py", ".db", ".sqlite", ".sqlite3", ".env")):
            abort(404)

        if request.path in LEGACY_REDIRECTS:
            return redirect(LEGACY_REDIRECTS[request.path], code=301)

        primary_host = os.getenv("PRIMARY_DOMAIN", "").strip()
        if primary_host and request.host != primary_host and not request.path.startswith("/api/health"):
            return redirect(f"https://{primary_host}{request.full_path.rstrip('?')}", code=301)

    @app.after_request
    def add_security_headers(resp):
        resp.headers["X-Content-Type-Options"] = "nosniff"
        resp.headers["X-Frame-Options"] = "DENY"
        resp.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
        resp.headers["Permissions-Policy"] = "camera=(), microphone=(), geolocation=()"
        resp.headers["Content-Security-Policy"] = (
            "default-src 'self'; "
            "script-src 'self' 'unsafe-inline' https://www.googletagmanager.com; "
            "style-src 'self' 'unsafe-inline'; "
            "img-src 'self' data: blob:; "
            "media-src 'self' blob:; "
            "connect-src 'self' https://www.google-analytics.com; "
            "frame-ancestors 'none';"
        )
        if request.is_secure or request.headers.get("X-Forwarded-Proto") == "https":
            resp.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
        return resp

    @app.errorhandler(413)
    def payload_too_large(_err):
        return jsonify({"error": "Uploaded payload exceeds maximum allowed size"}), 413

    @app.errorhandler(429)
    def rate_limit_exceeded(_err):
        return jsonify({"error": "Rate limit exceeded. Please slow down and try again."}), 429

    @app.errorhandler(500)
    def internal_server_error(_err):
        return jsonify({"error": "Internal server error"}), 500

    def _api_info_payload():
        return {
            "service": "CrimeVision AI - Intelligent Multimodal Forensic Analysis Platform",
            "version": "1.0.0",
            "status": "operational",
            "endpoints": {
                "health": "/api/health",
                "auth_register": "/api/auth/register",
                "auth_login": "/api/auth/login",
                "cases": "/api/upload/cases",
                "upload": "/api/upload/evidence",
                "demo": "/api/upload/demo",
                "process_case": "/api/process/case/<case_id>",
                "results": "/api/results/<case_id>",
                "pdf_report": "/api/results/<case_id>/report/pdf",
                "chat": "/api/chat/<case_id>",
                "contact": "/api/contact",
            },
        }

    @app.route("/api", methods=["GET"])
    def api_root():
        return jsonify(_api_info_payload()), 200

    @app.route("/api/health", methods=["GET"])
    def health():
        return jsonify({"status": "healthy"}), 200

    @app.route("/robots.txt", methods=["GET"])
    def robots_txt():
        base = request.url_root.rstrip("/")
        body = f"User-agent: *\nAllow: /\nDisallow: /api/\n\nSitemap: {base}/sitemap.xml\n"
        return Response(body, status=200, mimetype="text/plain")

    @app.route("/sitemap.xml", methods=["GET"])
    def sitemap_xml():
        base = request.url_root.rstrip("/")
        urls = [
            ("", "1.0"),
            ("overview", "0.9"),
            ("timeline", "0.8"),
            ("images", "0.8"),
            ("video", "0.8"),
            ("audio", "0.8"),
            ("scene3d", "0.8"),
            ("privacy", "0.4"),
            ("contact", "0.7"),
        ]
        entries = "\n".join(
            f"  <url><loc>{html.escape(base)}/{path}</loc><priority>{prio}</priority></url>"
            for path, prio in urls
        )
        xml_body = (
            '<?xml version="1.0" encoding="UTF-8"?>\n'
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
            f"{entries}\n"
            "</urlset>\n"
        )
        return Response(xml_body, status=200, mimetype="application/xml")

    @app.route("/", defaults={"path": ""}, methods=["GET"])
    @app.route("/<path:path>", methods=["GET"])
    def index(path: str):
        if serve_spa:
            candidate = (dist_dir / path).resolve() if path else None
            if candidate and candidate.is_relative_to(dist_dir.resolve()) and candidate.is_file():
                return send_from_directory(str(dist_dir), path)

            index_file = dist_dir / "index.html"
            raw_html = index_file.read_text(encoding="utf-8")
            route_key = path.strip("/")
            base_url = request.url_root.rstrip("/")
            if route_key in ROUTE_SEO_META:
                rendered = _render_ssr_page(raw_html, route_key, base_url, is_404=False)
                return Response(rendered, status=200, mimetype="text/html")

            rendered_404 = _render_ssr_page(raw_html, route_key, base_url, is_404=True)
            return Response(rendered_404, status=404, mimetype="text/html")

        if path:
            return jsonify({"error": "Not found"}), 404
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
