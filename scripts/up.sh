#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"

if [ ! -f "${ENV_FILE}" ]; then
    echo "[up.sh] .env not found; creating from .env.example (synthetic lab-only values)."
    cp "${ROOT_DIR}/.env.example" "${ENV_FILE}"
fi

echo "[up.sh] Starting BankSOC Lab stack..."
docker compose -f "${ROOT_DIR}/infra/compose.yaml" --env-file "${ENV_FILE}" "$@" up -d --build
docker compose -f "${ROOT_DIR}/infra/compose.yaml" ps
