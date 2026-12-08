# BankSOC Lab — Known Limitations

1. **Docker Bridge Visibility:** Intra-subnet traffic (e.g., host-to-host within `corp`) does not traverse the `firewall` container and is only visible to `sensor` if attached to the same bridge interface.
2. **Kernel `auditd` in Containers:** `auditd` inside `corp-linux` relies on the host Linux kernel audit subsystem (`AUDIT_CONTROL` / `AUDIT_WRITE`). On restricted container runtimes or rootless Docker, `auditctl` may fall back gracefully without kernel audit events; `syscheck` (Wazuh FIM) and `rsyslog` remain functional.
3. **Single-Interface Sensor:** By default, `sensor` captures on `SENSOR_IFACE` (`eth0`). Multi-interface capture across `soc_mgmt`, `dmz`, and `corp` requires setting `SENSOR_IFACE=any` or running separate `af-packet` blocks in `suricata.yaml`.
4. **Synthetic Scope:** All accounts, IPs, and services are synthetic lab-only placeholders and do not represent production banking scale or controls.
5. **Resource Requirements:** Running the full `--profile siem` stack (`wazuh-indexer` + `wazuh-dashboard`) requires at least 6–8 GB of available RAM.
