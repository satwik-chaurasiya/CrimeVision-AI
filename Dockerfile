# Stage 1: Build React + Three.js Frontend
FROM node:20-alpine AS frontend-builder
WORKDIR /frontend
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

# Stage 2: Python Flask + Gunicorn Production Server
FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 libsndfile1 ffmpeg \
    && rm -rf /var/lib/apt/lists/*

COPY backend/requirements-render.txt ./requirements-render.txt
RUN pip install --no-cache-dir -r requirements-render.txt

COPY backend/ ./
COPY --from=frontend-builder /frontend/dist /app/frontend_dist

ENV PYTHONUNBUFFERED=1
ENV CRIMEVISION_MODEL_MODE=lightweight
ENV PRELOAD_MODELS=false
ENV SERVE_FRONTEND=true
ENV FRONTEND_DIST_DIR=/app/frontend_dist
ENV PORT=10000

EXPOSE 10000

CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:${PORT:-10000} --workers 1 --threads 4 --timeout 120 app:app"]
