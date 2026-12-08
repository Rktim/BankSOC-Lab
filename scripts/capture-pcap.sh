#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DURATION="${1:-30}"
OUT_DIR="${ROOT_DIR}/evidence"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="${OUT_DIR}/banksoc-${TS}.pcapng"

mkdir -p "${OUT_DIR}"
echo "[capture-pcap] Capturing ${DURATION}s of traffic on banksoc-sensor -> ${OUT_FILE}"
docker exec banksoc-sensor tshark -i "${SENSOR_IFACE:-eth0}" -a duration:"${DURATION}" -w /tmp/capture.pcapng
docker cp banksoc-sensor:/tmp/capture.pcapng "${OUT_FILE}"
docker exec banksoc-sensor rm -f /tmp/capture.pcapng

sha256sum "${OUT_FILE}" > "${OUT_FILE}.sha256"
echo "[capture-pcap] Saved ${OUT_FILE} and SHA-256 checksum."
