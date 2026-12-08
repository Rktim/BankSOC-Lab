#!/bin/sh
set -eu

# Ensure IPv4 forwarding is enabled (usually set via compose sysctls)
if [ "$(cat /proc/sys/net/ipv4/ip_forward 2>/dev/null || echo 0)" != "1" ]; then
    sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward
fi

# Load BankSOC nftables policy
nft -f /etc/nftables.conf

mkdir -p /var/log/banksoc
touch /var/log/banksoc/firewall.log

# Start rsyslogd or ulogd/dmesg tail fallback to capture BANKSOC-DROP/ALLOW logs
if command -v rsyslogd >/dev/null 2>&1; then
    rsyslogd
fi

echo "[firewall] nftables policy loaded:"
nft list ruleset

# Stream kernel/nftables firewall logs to /var/log/banksoc/firewall.log if dmesg is accessible
while true; do
    if dmesg -T 2>/dev/null | grep -E "BANKSOC-(DROP|ALLOW):" >> /var/log/banksoc/firewall.log.tmp 2>/dev/null; then
        sort -u /var/log/banksoc/firewall.log.tmp >> /var/log/banksoc/firewall.log
        : > /var/log/banksoc/firewall.log.tmp
    fi
    sleep 5
done
