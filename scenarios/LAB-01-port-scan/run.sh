#!/usr/bin/env bash
set -euo pipefail

# LAB-01: Authorized Nmap port & service scan from attacker (10.0.0.10) to dmz-web (10.10.10.10)
TARGET_IP="10.10.10.10"

echo "[LAB-01] Starting authorized Nmap scan from banksoc-attacker -> ${TARGET_IP}..."
echo "[LAB-01] Timestamp (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"

docker exec banksoc-attacker nmap -sS -sV --top-ports 100 -T4 "${TARGET_IP}"

echo "[LAB-01] Completed. Check Suricata eve.json, Zeek conn.log, nftables firewall.log, and Wazuh alerts."
