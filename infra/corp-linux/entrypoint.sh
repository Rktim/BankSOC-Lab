#!/bin/bash
set -euo pipefail

LAB_USER="${CORP_TEST_USER:-labuser}"
LAB_PASS="${CORP_TEST_PASSWORD:-SyntheticLabOnly_UserPass_2026!}"

# Create synthetic lab user if absent
if ! id "$LAB_USER" >/dev/null 2>&1; then
    useradd -m -s /bin/bash "$LAB_USER"
fi
echo "${LAB_USER}:${LAB_PASS}" | chpasswd

# Ensure host keys exist
ssh-keygen -A >/dev/null 2>&1

# Ensure log files exist for collection
mkdir -p /var/log/banksoc /var/log/audit /etc/banksoc
touch /var/log/auth.log /var/log/syslog /var/log/audit/audit.log

# Start rsyslog
rsyslogd

# Load auditd rules if kernel audit is available in container
if command -v auditctl >/dev/null 2>&1; then
    auditctl -R /etc/audit/rules.d/banksoc.rules >/dev/null 2>&1 || true
fi

# Ensure default route points to BankSOC firewall
ip route replace default via 10.20.10.1 2>/dev/null || true

# Start sshd in foreground
exec /usr/sbin/sshd -D -e
