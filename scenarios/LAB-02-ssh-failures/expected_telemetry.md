# LAB-02: Expected Telemetry & Investigation Queries

## 1. Linux Endpoint (`/var/log/auth.log` / `journald`)
- `Failed password for labuser from 127.0.0.1 port ... ssh2` or `Connection closed by authenticating user labuser`

## 2. Wazuh Alerts
- Rule `100200` (level 5): individual SSH authentication failure
- Rule `100201` (level 10): 5+ failed SSH logins within 60 seconds from the same source IP (MITRE `T1110.001`)

## 3. Analyst Investigation Checklist (from `spec.md` Section 8)
1. Record Wazuh alert ID and UTC timestamp.
2. Identify source IP, destination host (`10.20.10.30`), username (`labuser`), and failure count in 60s window.
3. Check for any subsequent successful login (`Accepted password` / `Accepted publickey`) from the same source.
4. Verify `nftables` / Zeek logs to confirm `wan_sim` could not reach `10.20.10.30:22`.
