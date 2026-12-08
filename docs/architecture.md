# BankSOC Lab — Architecture

## Overview

BankSOC Lab models a four-zone enterprise banking network using isolated Docker Compose networks (`internal: true`), a stateful `nftables` router, a passive IDS/NSM sensor (`Suricata` + `Zeek` + `tshark`), an endpoint (`corp-linux` with `auditd`, `rsyslog`, and Wazuh agent config), a DMZ web API (`dmz-web`), and a centralized SIEM (`Wazuh`).

## Telemetry Pipeline

1. **Generate:** `attacker`, `dmz-web`, and `corp-linux` generate network and endpoint events.
2. **Enforce & Log:** `firewall` (`nftables`) enforces default-deny inter-zone rules and logs `BANKSOC-DROP:` / `BANKSOC-ALLOW:` events.
3. **Inspect:** `sensor` captures packets (`tshark`), runs passive IDS signatures (`Suricata` EVE JSON), and extracts protocol metadata (`Zeek` JSON logs).
4. **Centralize:** `wazuh` ingests endpoint `auth.log`/`audit.log`/`syscheck`, firewall logs, Suricata `eve.json`, and Zeek `conn.log`/`notice.log`.
5. **Detect & Investigate:** Custom decoders (`detections/wazuh-decoders/local_decoder.xml`) and rules (`detections/wazuh-rules/local_rules.xml`, IDs `100100+`) map detections to MITRE ATT&CK and feed analyst triage.
