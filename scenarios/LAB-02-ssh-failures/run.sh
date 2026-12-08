#!/usr/bin/env bash
set -euo pipefail

# LAB-02: Simulate 6 failed SSH authentication attempts against corp-linux (10.20.10.30)
TARGET_IP="10.20.10.30"
LAB_USER="${CORP_TEST_USER:-labuser}"

echo "[LAB-02] Simulating 6 failed SSH logins against ${TARGET_IP} for user '${LAB_USER}'..."
echo "[LAB-02] Timestamp (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"

for i in $(seq 1 6); do
    docker exec banksoc-corp-linux bash -c \
        "sshpass -p 'WrongLabPass_${i}' ssh -o StrictHostKeyChecking=no -o ConnectTimeout=3 ${LAB_USER}@127.0.0.1 exit 2>/dev/null || true"
    # Fallback if sshpass is not installed: trigger ssh auth failure via BatchMode/NumberOfPasswordPrompts
    docker exec banksoc-corp-linux bash -c \
        "ssh -o StrictHostKeyChecking=no -o BatchMode=yes -o ConnectTimeout=2 ${LAB_USER}@127.0.0.1 exit 2>/dev/null || true"
done

echo "[LAB-02] Completed 6 failed SSH attempts. Check /var/log/auth.log on banksoc-corp-linux and Wazuh rule 100201."
