#!/usr/bin/env bash
set -euo pipefail

# LAB-03: Test unexpected Corp -> DMZ and WAN-SIM -> Corp blocked connections
echo "[LAB-03] Timestamp (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"

echo "[LAB-03] 1/2 Attempting unexpected Corp (10.20.10.30) -> DMZ (10.10.10.10:80) connection (expect timeout/drop)..."
docker exec banksoc-corp-linux curl -s --connect-timeout 3 http://10.10.10.10/health || echo "[LAB-03] Corp -> DMZ blocked as expected."

echo "[LAB-03] 2/2 Attempting blocked WAN-SIM (10.0.0.10) -> Corp (10.20.10.30:22) connection (expect timeout/drop)..."
docker exec banksoc-attacker nc -z -w 3 10.20.10.30 22 2>/dev/null || echo "[LAB-03] WAN-SIM -> Corp blocked as expected."

echo "[LAB-03] Completed. Inspect firewall.log (BANKSOC-DROP), Suricata SID 9000301/9000302, Zeek conn.log, and Wazuh rule 100300."
