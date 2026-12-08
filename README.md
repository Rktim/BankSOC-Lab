<div align="center">

<img src="docs/assets/banksoc-icon.png" alt="BankSOC Lab Icon" width="110" />

# BankSOC Lab

**Isolated 4-Zone Enterprise Security Monitoring, Detection Engineering & Incident Response Lab**

[![Version](https://img.shields.io/badge/version-0.1.0-00e5a3?style=flat-square)](spec.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)
[![Docker Compose](https://img.shields.io/badge/Docker-Compose-2496ED?style=flat-square&logo=docker&logoColor=white)](infra/compose.yaml)
[![Wazuh](https://img.shields.io/badge/SIEM-Wazuh%204.9-00A9E0?style=flat-square)](infra/wazuh/ossec.conf)
[![Suricata](https://img.shields.io/badge/IDS-Suricata-E74C3C?style=flat-square)](detections/suricata-rules/local.rules)
[![Zeek](https://img.shields.io/badge/NSM-Zeek%20JSON-2ECC71?style=flat-square)](infra/zeek/local.zeek)
[![nftables](https://img.shields.io/badge/Firewall-nftables-F39C12?style=flat-square)](infra/firewall/nftables.conf)
[![Tests](https://img.shields.io/badge/tests-8%2F8%20passing-00e5a3?style=flat-square)](tests/test_lab_configs.py)

</div>

---

## Overview

**BankSOC Lab** is a reproducible, pure cybersecurity engineering lab (zero AI/ML) modeled around a segmented banking network. It pairs stateful default-deny firewall enforcement, network IDS/NSM, endpoint telemetry (`journald`, `auditd`, FIM), and centralized SIEM correlation with repeatable ATT&CK-aligned attack simulations and evidence-backed incident records.

- **Pure Security Engineering:** No AI, no autonomous blocking—every detection is deterministic, testable, and mapped to raw evidence.
- **4 Isolated Zones:** `WAN-SIM` (`10.0.0.0/24`), `DMZ` (`10.10.10.0/24`), `Corporate` (`10.20.10.0/24`), and `SOC / Management` (`10.30.10.0/24`).
- **End-to-End Evidence:** Produces PCAPs (`tshark` / Wireshark), Suricata EVE JSON, `nftables` logs, Wazuh alerts, and SHA-256 checksummed evidence bundles.

---

## Architecture

```mermaid
flowchart TB
  A["Attacker / Test Host\nWAN-SIM (10.0.0.10)"] --> F["nftables Firewall Router\nDefault-Deny Inter-Zone Policy"]
  F -->|"TCP 80/443 only"| D["DMZ Web Server\n10.10.10.10"]
  F -->|"Blocked from WAN"| C["Corporate Linux Endpoint\n10.20.10.30 (journald / auditd / sshd)"]
  F -->|"Telemetry 1514/1515/514"| S["SOC / Management\n10.30.10.0/24"]
  D -. "Mirrored / Bridge Capture" .-> N["Sensor\nSuricata + Zeek + tshark PCAP"]
  C -. "Endpoint Logs" .-> W["Wazuh SIEM 4.9\n10.30.10.10"]
  N --> W
```

---

## Core Scenarios

| ID | Scenario | Tools & Telemetry | Verified Behaviour |
|---|---|---|---|
| `LAB-01` | Authorized port & service scan against DMZ | `nmap`, Suricata, `tshark`, `nftables` | Identifies scanner, `80/tcp` open `nginx 1.27.5`, `443/tcp` closed, 98 filtered |
| `LAB-02` | Repeated failed SSH authentication | `sshd`, `journald`, Wazuh (`100201`) | Fires brute-force alert across 6 failed attempts in correlation window |
| `LAB-03` | Blocked inter-zone connection probes | `nftables`, Suricata (`9000301`/`9000302`), Wazuh (`100300`) | Verifies Corp→DMZ and WAN→Corp drops with logged policy evidence |
| `LAB-04` | File integrity & suspicious command audit | Wazuh FIM (`100400`), `auditd` (`100401`) | Detects synthetic policy file tampering and privileged command execution |

---

## Quickstart

```bash
# 1. Start the isolated 4-zone Docker stack
./scripts/up.sh

# 2. Verify default-deny firewall segmentation (5 checks)
./scripts/verify-policy.sh

# 3. Run live scenarios and export SHA-256 evidence bundle
./scenarios/LAB-01-port-scan/run.sh
./scenarios/LAB-02-ssh-failures/run.sh
./scenarios/LAB-03-internal-connections/run.sh
./scenarios/LAB-04-linux-fim-audit/run.sh
./scripts/export-evidence.sh LIVE-RUN

# 4. Tear down stack and volumes
./scripts/down.sh
```

---

## Verified Test Results

| Check | Scope | Result |
|---|---|---|
| `python3 -m pytest tests/test_lab_configs.py -v` | Compose networks, `nftables` policy, Wazuh XML, Suricata rules, Zeek JSON, YAML scenarios, secret scan | **8 passed** (`0.04s`) |
| `docker compose -f infra/compose.yaml config -q` | Compose schema validation | **Exit 0** |
| `./scripts/verify-policy.sh` (Live) | Live inter-zone allow/deny checks across `wan_sim`, `dmz`, `corp`, `soc_mgmt` | **5/5 passed** |
| Live Scenarios (`LAB-01`–`LAB-04`) | Live Docker execution + evidence export (`evidence/LIVE-RUN-20261208T164018Z/`) | **4/4 completed** (`82K` Suricata EVE, `18K` PCAPNG, `20K` syslog, `SHA256SUMS.txt`) |

---

## Documentation & License

- [Architecture](docs/architecture.md) · [Network Plan](docs/network-plan.md) · [Detection Matrix](docs/detection-matrix.md) · [Incident Response](docs/incident-response.md) · [Limitations](docs/limitations.md) · [Build Specification](spec.md)
- Released under the [MIT License](LICENSE).
