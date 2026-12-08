#!/usr/bin/env bash
set -o errexit

pip install --upgrade pip
pip install -r backend/requirements-render.txt

if command -v npm >/dev/null 2>&1; then
  cd frontend
  npm ci
  npm run build
  cd ..
fi
