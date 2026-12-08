#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCENARIO="${1:-LAB-01}"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
DEST="${ROOT_DIR}/evidence/${SCENARIO}-${TS}"

mkdir -p "${DEST}"
echo "[export-evidence] Exporting sanitized telemetry for ${SCENARIO} into ${DEST}..."

docker exec banksoc-firewall cat /var/log/banksoc/firewall.log > "${DEST}/firewall.log" 2>/dev/null || true
docker exec banksoc-sensor tail -n 500 /var/log/suricata/eve.json > "${DEST}/suricata-eve.json" 2>/dev/null || true
docker exec banksoc-sensor tail -n 500 /var/log/zeek/conn.log > "${DEST}/zeek-conn.log" 2>/dev/null || true
docker exec banksoc-sensor sh -c 'cat /var/log/banksoc/pcap/*.pcapng 2>/dev/null | head -c 5242880' > "${DEST}/capture.pcapng" 2>/dev/null || true
docker exec banksoc-corp-linux tail -n 200 /var/log/auth.log > "${DEST}/corp-auth.log" 2>/dev/null || true
docker exec banksoc-corp-linux tail -n 200 /var/log/syslog > "${DEST}/corp-syslog.log" 2>/dev/null || true
docker exec banksoc-wazuh tail -n 200 /var/ossec/logs/alerts/alerts.json > "${DEST}/wazuh-alerts.json" 2>/dev/null || true

(cd "${DEST}" && sha256sum * > SHA256SUMS.txt 2>/dev/null || true)
echo "[export-evidence] Done. Review outputs before committing to ensure no sensitive data."
