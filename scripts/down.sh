#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[down.sh] Stopping BankSOC Lab stack and removing volumes..."
docker compose -f "${ROOT_DIR}/infra/compose.yaml" --profile siem down -v
