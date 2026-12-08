# BankSOC Lab — Enterprise Security Monitoring & Incident Response

> **Project type:** Pure cybersecurity engineering (no AI/ML)  
> **Status:** Build specification  
> **Primary focus:** Network security, SIEM, IDS/NSM, endpoint telemetry, detection engineering, threat hunting, incident response  
> **Environment:** Local, isolated lab; synthetic identities and data only

## 1. Project summary

BankSOC Lab is a reproducible, small-enterprise security operations environment modelled around a fictional banking network. It combines network segmentation, firewall enforcement, network intrusion detection, network security monitoring, endpoint telemetry, centralized log analysis, alert triage and incident-response exercises.

The purpose is to demonstrate how security controls work together—not merely to install a collection of tools. Every attack simulation must have a documented hypothesis, expected telemetry, detection rule, investigation procedure, evidence and test result.

**One-line description:** Build and operate a miniature banking SOC in an isolated virtual network, from packet capture to incident report.

## 2. Goals

- Design and enforce network zones using a stateful firewall and default-deny inter-zone rules.
- Collect endpoint, firewall and network telemetry in one SIEM.
- Configure and write detection content for Suricata and Wazuh.
- Use Zeek and Wireshark to investigate network activity and PCAPs.
- Detect and investigate a small, well-defined set of ATT&CK-aligned behaviours.
- Demonstrate the full analyst workflow: triage, scoping, evidence collection, containment recommendation, recovery and lessons learned.
- Measure detection quality and document false positives and blind spots.
- Make the lab reproducible through versioned configuration, runbooks and test cases.

## 3. Non-goals

- No production banking connectivity, real customer data, real credentials or real payment systems.
- No deployment to public cloud or the public internet in the initial release.
- No autonomous blocking or destructive response actions. Response actions remain manual and approval-based.
- No claim that a lab reproduces a bank's real network scale, controls or threat environment.
- No AI, LLM, anomaly-detection model or automated threat judgement in this project.

## 4. Threat model and safety boundary

The lab assumes an attacker-controlled VM can reach only the explicitly configured simulation network. The attacker VM must not have a bridged interface to a home, campus, company or public network. Never scan or test systems outside the lab or systems for which explicit authorization exists.

Use benign test accounts, synthetic files, reserved lab IP ranges and intentionally vulnerable or purpose-built test services only. Do not use real malware. For endpoint behaviour tests, prefer documented Atomic Red Team tests or hand-crafted harmless events, after reviewing each test's prerequisites and effects.

## 5. Lab topology

Start with four lightweight virtual network segments (runnable via **Docker Compose networks** on one machine, or VMs if you prefer). The addresses below are **example private lab ranges**, not addresses belonging to a real bank.

| Zone | Example subnet | Example systems | Policy intent |
|---|---|---|---|
| WAN-SIM / attacker | `10.0.0.0/24` | Attacker/test container `10.0.0.10`; firewall WAN `10.0.0.1` | Simulated untrusted side; no direct route to host LAN |
| DMZ | `10.10.10.0/24` | Lightweight Web/API test server `10.10.10.10` | Publish only explicitly approved test services |
| Corporate | `10.20.10.0/24` | Linux endpoint/server `10.20.10.30` (optional Windows + Sysmon VM `10.20.10.20` in v1.1) | User and server workloads; least-privilege access |
| SOC / management | `10.30.10.0/24` | Single-node Wazuh, Zeek and Suricata sensors | Monitoring and administration; tightly restricted inbound access |

### Network diagram

```mermaid
flowchart TB
  A[Attacker / Test Host\nWAN-SIM] --> F[Firewall / Router\nnftables container or pfSense]
  F --> D[DMZ\nWeb / API test server]
  F --> C[Corporate LAN\nLinux endpoint]
  F --> S[SOC / Management]
  D -. mirrored traffic / shared net .-> N[Zeek + Suricata Sensor]
  C -. endpoint logs .-> W[Wazuh Agent]
  D -. host logs .-> W
  N --> W[Wazuh Single-Node SIEM]
  W --> I[Wazuh Indexer + Dashboard]
  S --> I
```

**Important sensor-placement note:** Zeek and Suricata need visibility into the traffic being analysed. In a Docker/Linux setup, attach the sensor to the monitored bridge/interface (or replay captured PCAPs directly); in a VM setup, configure a virtual switch port mirror. Document exactly which links are visible and which are not.

### Firewall baseline

- Default deny between zones; add narrowly scoped allow rules with comments and logging.
- Permit only required management access from the management segment.
- Permit endpoints to send telemetry to the designated monitoring services.
- Expose only the intended test service from WAN-SIM to the DMZ.
- Do not allow WAN-SIM to initiate connections into Corporate or SOC.
- Export and version-control a sanitized firewall configuration (`nftables.conf` or pfSense export); remove secrets before committing.

## 6. Technology choices

Keep the initial stack lightweight so it runs on a single developer machine (8–16 GB RAM):

| Component | Role | Required evidence of use |
|---|---|---|
| Linux `nftables` router (or pfSense VM) | Routing, stateful firewall, zone policy, firewall logs | Ruleset file, allowed/blocked connectivity tests |
| Suricata | Network IDS in passive IDS mode | EVE JSON events, custom rules, rule test results |
| Zeek | Network security monitoring and protocol metadata | `conn.log`, `dns.log`, `http.log`, `ssh.log`, `notice.log` JSON logs |
| Wazuh (single-node Docker) | SIEM central collection, decoding, rules and dashboard | Enrolled agent(s), custom decoders/rules, alert records |
| Linux `auditd` / `journald` | Linux security, process and authentication telemetry | Audit rules, collected authentication/system events |
| `tshark` / Wireshark | Packet inspection and PCAP investigation | Saved filters, annotated PCAP findings |
| Nmap | Authorized asset discovery and lab scanning | Before/after inventory and correlated scan alert |

*(Optional v1.1 extension: add a Windows VM with Sysmon if you have extra RAM and want Windows endpoint telemetry.)*

Do not treat these tools as interchangeable: Suricata is signature/protocol-aware IDS/IPS; Zeek produces rich network activity logs; Wazuh centralizes and analyses endpoint/network logs; Wireshark is an analyst packet-analysis tool.

## 7. Core data and alert pipeline

1. **Generate or capture telemetry:** firewall logs, Suricata EVE JSON, Zeek logs, Linux `journald`/`auditd` authentication and audit logs, and PCAP captures for Wireshark/`tshark`.
2. **Collect:** Wazuh agents collect endpoint events; the sensor forwards network logs using supported file/syslog collection methods.
3. **Parse and normalize:** Wazuh decoders extract fields; retain original event fields and timestamps. Record source hostname, source product and sensor identity.
4. **Detect:** built-in and custom Wazuh rules, Suricata signatures and Zeek notices identify suspicious activity.
5. **Triage:** analyst checks severity, source/destination, host criticality, time window, rule rationale and related events.
6. **Investigate:** pivot from alert to Zeek connection/DNS/HTTP records, endpoint process events, firewall decisions and PCAP evidence.
7. **Respond:** follow a written playbook. In the first release, response actions are documented/manual, not automatically executed.
8. **Close and improve:** preserve evidence, record outcome, tune detections and update the test case.

### Event evidence fields

Every normalized incident record should retain, where available:

- `event_time` in UTC and the original source timestamp.
- `source_product`, `sensor_id`, `host_id` and `event_id` / flow identifier.
- `src_ip`, `src_port`, `dst_ip`, `dst_port`, `network_transport` and protocol.
- `username`, process name, process ID and parent process where applicable.
- `rule_id`, signature name, severity and MITRE ATT&CK mapping when supported.
- Original event reference or raw-event hash so an analyst can retrieve the source evidence.

Do not invent missing values. Use `null`/unknown and record data-source limitations.

## 8. Required detection and investigation scenarios

All scenarios must run only against lab assets. The following are the minimum test cases.

| ID | Scenario | Sources & Tools | Expected result |
|---|---|---|---|
| LAB-01 | Authorized **Nmap** port/service scan against the DMZ test host | Nmap, Firewall, Suricata, Zeek, Wireshark/`tshark` | Identify scanner, target, ports, time window, PCAP packet trace, and whether firewall policy allowed or blocked traffic |
| LAB-02 | Repeated failed SSH authentication to the Linux test server | Linux `journald` (`sshd` auth logs), Wazuh | Alert on repeated failures; show source, target account, count/window and baseline rule threshold |
| LAB-03 | Unexpected host-to-host connection from Corporate to DMZ or blocked zone | Zeek, Suricata, firewall logs, Wireshark/`tshark` | Correlate source host, destination host, service, PCAP flow, and firewall deny/allow decision |
| LAB-04 | File integrity change or suspicious command execution on Linux endpoint | Wazuh FIM, `auditd`, `journald` | Detect create/modify/delete or flagged command and show path/process, user and event time |

*(Optional v1.1 scenarios: Windows Sysmon process execution and controlled outbound file transfer.)*

For each scenario, create: `hypothesis.md`, safe execution command/script, expected alert, evidence bundle, and observed result.

### Example analyst workflow

For LAB-02, an analyst should:

1. Open the Wazuh alert and record its ID and UTC timestamp.
2. Identify source IP, destination host, username and the number of failures in the correlation window.
3. Search surrounding authentication events for a successful login from the same source or account.
4. Check Zeek/firewall records to establish whether the source could reach other hosts.
5. Compare activity with the test baseline and document legitimate explanations.
6. Recommend temporary source isolation or account protection only when supported by evidence and an authorized operator.
7. Preserve raw events and close the exercise with a report.

## 9. Detection-engineering requirements

- Keep custom Wazuh rules and decoders in the documented local customization directories; never patch vendor ruleset files directly.
- Assign unique custom rule IDs in the recommended user range and document rule owner, rationale, ATT&CK mapping and test case.
- Include both positive and negative tests: expected malicious-like event should alert; similar benign event should not.
- Version Suricata rules and document rule source, revision, update date and local modifications.
- Keep a detection matrix mapping each scenario to data sources, rules, expected alert and known blind spots.
- Avoid alerting on a single raw indicator without context where aggregation/correlation is appropriate.

## 10. Incident-response artifacts

Use a consistent incident record:

```yaml
incident_id: LAB-INC-0001
status: investigated
severity: medium
first_seen_utc: "<UTC timestamp from the test run>"
last_seen_utc: "<UTC timestamp from the test run>"
summary: "Repeated failed SSH authentication in the isolated lab"
entities:
  source_ip: "10.0.0.10"
  destination_host: "10.20.10.30"
evidence:
  - source: "wazuh-alert"
    event_id: "<captured event identifier>"
    sha256: "<hash of exported evidence file>"
analysis: "<evidence-based analyst notes>"
response_actions:
  - action: "<proposed action>"
    approved_by: null
    completed: false
lessons_learned: []
```

Angle-bracketed fields above are schema placeholders, not real event data. Populate them from the actual lab run. Never commit secrets, private keys, credentials or unredacted personal data.

## 11. Metrics and acceptance criteria

Report results per scenario and across the complete exercise set.

- **Detection coverage:** number of implemented scenarios with an expected detection / total scenarios tested.
- **Precision:** `TP / (TP + FP)` for a clearly defined test window and labelled test set.
- **Recall:** `TP / (TP + FN)` for that same test set.
- **False-positive rate:** `FP / (FP + TN)` when a valid negative set exists.
- **MTTD:** alert creation time minus the known simulation start time; report median and p95 across repeated runs where possible.
- **Telemetry completeness:** expected source events received / events generated in a controlled test.

A release is accepted when:

- The four network zones exist (Docker Compose or VMs) and all inter-zone tests match documented policy.
- Wazuh receives and displays telemetry from the Linux endpoint, the firewall and the network sensor.
- All four core scenario procedures are reproducible and include evidence.
- At least four custom detections are tested with positive and negative cases.
- Every incident has a documented triage and closure record.
- The repository includes topology, sanitized configurations, one-command setup/teardown (`docker compose up/down` or scripts), troubleshooting and limitations.

Do not publish a detection-accuracy percentage without showing the test population, labels, denominator and false-positive/false-negative counts.

## 12. Suggested repository structure

```text
banksoc-lab/
├── spec.md
├── README.md
├── docs/
│   ├── architecture.md
│   ├── network-plan.md
│   ├── detection-matrix.md
│   ├── incident-response.md
│   └── limitations.md
├── infra/
│   ├── compose.yaml          # single-command local lab stack
│   ├── firewall/             # nftables rules (or pfSense export)
│   ├── wazuh/                # agent and manager configuration
│   ├── suricata/             # suricata.yaml and custom rules
│   └── zeek/                 # scripts and log configuration
├── detections/
│   ├── wazuh-rules/
│   ├── wazuh-decoders/
│   └── suricata-rules/
├── scenarios/
│   ├── LAB-01-port-scan/
│   ├── LAB-02-ssh-failures/
│   ├── LAB-03-internal-connections/
│   └── LAB-04-linux-fim-audit/
├── evidence/                 # sanitized outputs only; no secrets
└── scripts/                  # setup, validation and teardown helpers
```

## 13. Implementation phases

1. **Foundation:** create the `compose.yaml` 4-zone networks, lightweight `nftables` firewall, and validate allow/deny policy.
2. **Telemetry:** start single-node Wazuh, enroll the Linux endpoint (`journald` + `auditd` + FIM), and collect firewall logs.
3. **Network visibility:** add Zeek, Suricata, and PCAP capture (`tshark` / Wireshark) on the monitored bridge/PCAP path; verify logs land in Wazuh.
4. **Detection engineering:** implement and test the four core scenarios (including Nmap scan & Wireshark PCAP verification) and custom rules (positive + negative cases).
5. **SOC workflow & evaluation:** write short analyst runbooks, incident records, measure precision/recall/MTTD, and publish a reproducible demo.

## 14. Official resources and references

Use these as the primary implementation references. Prefer the documentation version matching the versions installed in the lab.

### Core platforms

- [Wazuh documentation](https://documentation.wazuh.com/current/) — architecture, installation, agents, rules, decoders and use cases.
- [Wazuh architecture](https://documentation.wazuh.com/current/getting-started/architecture.html) — agent, server, indexer and dashboard roles.
- [Wazuh custom rules](https://documentation.wazuh.com/current/user-manual/ruleset/rules/custom.html) — custom detection content.
- [Wazuh custom decoders](https://documentation.wazuh.com/current/user-manual/ruleset/decoders/custom.html) — parsing custom logs.
- [Wazuh File Integrity Monitoring](https://documentation.wazuh.com/current/getting-started/use-cases/file-integrity.html) — file change monitoring.
- [Suricata User Guide](https://docs.suricata.io/en/latest/) — IDS/IPS configuration and operation.
- [Suricata rule format](https://docs.suricata.io/en/latest/rules/intro.html) — signature structure and examples.
- [Suricata EVE JSON output](https://docs.suricata.io/en/latest/output/eve/eve-json-output.html) — machine-readable alert and event output.
- [Suricata rule management](https://docs.suricata.io/en/latest/rule-management/suricata-update.html) — official ruleset update tooling.
- [Zeek documentation](https://docs.zeek.org/en/current/) — network security monitoring, scripting and deployment.
- [Zeek common logs](https://docs.zeek.org/en/current/reference/logs/index.html) — connection, DNS, HTTP, SSH and other logs.
- [pfSense documentation](https://docs.netgate.com/pfsense/en/latest/) — firewall, interfaces, routing and VLANs.
- [Microsoft Sysmon](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon) — Windows process, network and system event telemetry.
- [Wireshark User's Guide](https://www.wireshark.org/docs/wsug_html/) — packet-analysis workflow and display filters.
- [Nmap Reference Guide](https://nmap.org/book/man.html) — authorized network discovery and scan behaviour.

### Security process and taxonomy

- [NIST SP 800-61 Rev. 3](https://csrc.nist.gov/pubs/sp/800/61/r3/final) — current NIST incident-response recommendations (published April 2025).
- [NIST SP 800-92](https://csrc.nist.gov/pubs/sp/800/92/final) — computer security log management guide.
- [MITRE ATT&CK Enterprise Matrix](https://attack.mitre.org/matrices/enterprise/) — technique taxonomy for mapping detections and exercises.
- [Atomic Red Team](https://github.com/redcanaryco/atomic-red-team) — documented, reproducible ATT&CK-aligned test library; inspect each test before execution.

## 15. Project completion definition

BankSOC Lab is complete when another engineer can clone the repository, follow the setup guide, build the isolated lab, replay or execute the documented safe scenarios, observe expected telemetry, investigate each alert and reproduce the published test results without access to the author's private machine or credentials.
