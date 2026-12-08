#!/bin/bash
set -euo pipefail

IFACE="${SENSOR_IFACE:-eth0}"
mkdir -p /var/log/suricata /var/log/zeek /var/log/banksoc/pcap

echo "[sensor] Starting BankSOC sensor on interface: ${IFACE}"

# Validate Suricata ruleset before starting
if command -v suricata >/dev/null 2>&1; then
    suricata -T -c /etc/suricata/suricata.yaml -l /var/log/suricata || true
    suricata -D -c /etc/suricata/suricata.yaml -i "${IFACE}" --pidfile /var/run/suricata.pid || true
fi

# Start Zeek if installed
if command -v zeek >/dev/null 2>&1; then
    cd /var/log/zeek
    zeek -i "${IFACE}" -C /opt/zeek/share/zeek/site/local.zeek &
fi

# Start rolling tshark PCAP capture
if command -v tshark >/dev/null 2>&1; then
    exec tshark -i "${IFACE}" -b duration:"${PCAP_ROTATE_SECONDS:-300}" -b files:10 -w /var/log/banksoc/pcap/banksoc-capture.pcapng
fi

exec sleep infinity
