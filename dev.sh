#!/usr/bin/env bash
# ════════════════════════════════════════════════════════════════════
# BookDork · scripts/dev.sh
# Script de inicio para desarrollo local (HTTP, sin QUIC)
# Para producción usar: python backend/main.py (con HTTP/3)
# ════════════════════════════════════════════════════════════════════
set -euo pipefail

echo "╔══════════════════════════════════════╗"
echo "║   BookDork — Entorno de desarrollo   ║"
echo "╚══════════════════════════════════════╝"

# ── 1. Verificar Python ────────────────────────────────────────────
if ! command -v python3 &>/dev/null; then
  echo "❌ Python 3 no encontrado. Instala Python 3.11+"
  exit 1
fi

# ── 2. Crear entorno virtual si no existe ─────────────────────────
if [ ! -d ".venv" ]; then
  echo "▶ Creando entorno virtual Python…"
  python3 -m venv .venv
fi
source .venv/bin/activate

# ── 3. Instalar dependencias ───────────────────────────────────────
echo "▶ Instalando dependencias Python…"
pip install -q -r backend/requirements.txt

# ── 4. Verificar .env ─────────────────────────────────────────────
if [ ! -f ".env" ]; then
  echo "⚠ No existe .env — copiando .env.example…"
  cp .env.example .env
  echo "  → Edita .env con tus valores antes de continuar."
fi

# ── 5. Verificar Meilisearch ──────────────────────────────────────
echo "▶ Verificando Meilisearch en http://localhost:7700…"
if ! curl -sf http://localhost:7700/health >/dev/null; then
  echo "⚠ Meilisearch no está corriendo."
  echo "  Inicia Meilisearch con:"
  echo "  docker run -d -p 7700:7700 getmeili/meilisearch:latest"
  echo "  O descarga desde: https://www.meilisearch.com/docs/learn/getting_started/installation"
fi

# ── 6. Iniciar el servidor de desarrollo (uvicorn, HTTP/1.1) ──────
echo ""
echo "🚀 Iniciando BookDork en http://localhost:8000 (modo desarrollo)"
echo "   Para HTTP/3 en producción: python backend/main.py"
echo "   Presiona Ctrl+C para detener"
echo ""

cd backend
SERVE_STATIC=true DEBUG=true \
  python -m uvicorn main:app \
    --host 0.0.0.0 \
    --port 8000 \
    --reload \
    --log-level info
