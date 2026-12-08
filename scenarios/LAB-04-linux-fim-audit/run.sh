#!/usr/bin/env bash
set -euo pipefail

# LAB-04: Trigger synthetic FIM change in /etc/banksoc/ and auditd execve telemetry on corp-linux
echo "[LAB-04] Timestamp (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "[LAB-04] Creating and modifying synthetic sensitive file /etc/banksoc/lab_policy.conf on banksoc-corp-linux..."

docker exec banksoc-corp-linux bash -c '
  mkdir -p /etc/banksoc
  echo "# synthetic-lab-marker $(date -u +%Y-%m-%dT%H:%M:%SZ)" > /etc/banksoc/lab_policy.conf
  chmod 600 /etc/banksoc/lab_policy.conf
  id
  uname -a
  logger -t banksoc-lab04 "LAB-04 synthetic FIM and command execution test executed"
'

echo "[LAB-04] Completed. Check Wazuh syscheck (rule 100400), auditd (/var/log/audit/audit.log, rule 100401), and /var/log/syslog."
