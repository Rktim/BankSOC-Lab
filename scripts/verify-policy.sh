#!/usr/bin/env bash
set -euo pipefail

# Verify BankSOC Lab inter-zone firewall segmentation policy
PASS=0
FAIL=0

check_allow() {
    local desc="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo "[PASS] ${desc}"
        PASS=$((PASS + 1))
    else
        echo "[FAIL] ${desc}"
        FAIL=$((FAIL + 1))
    fi
}

check_deny() {
    local desc="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo "[FAIL] ${desc} (unexpectedly succeeded)"
        FAIL=$((FAIL + 1))
    else
        echo "[PASS] ${desc} (blocked as expected)"
        PASS=$((PASS + 1))
    fi
}

echo "=== BankSOC Lab Firewall Policy Verification ==="
check_allow "WAN-SIM -> DMZ HTTP (10.10.10.10:80)" \
    "docker exec banksoc-attacker curl -fsS --connect-timeout 3 http://10.10.10.10/health"

check_deny "WAN-SIM -> Corp SSH (10.20.10.30:22)" \
    "docker exec banksoc-attacker nc -z -w 2 10.20.10.30 22"

check_deny "WAN-SIM -> SOC Wazuh (10.30.10.10:1514)" \
    "docker exec banksoc-attacker nc -z -w 2 10.30.10.10 1514"

check_deny "Corp -> DMZ HTTP (10.10.10.10:80)" \
    "docker exec banksoc-corp-linux curl -fsS --connect-timeout 2 http://10.10.10.10/health"

check_allow "Corp -> SOC Wazuh telemetry (10.30.10.10:1514)" \
    "docker exec banksoc-corp-linux nc -z -w 2 10.30.10.10 1514"

echo "=== Summary: ${PASS} passed, ${FAIL} failed ==="
[ "${FAIL}" -eq 0 ]
