# BankSOC Lab — Incident Response Playbook

Following NIST SP 800-61 Rev. 3 principles, all response actions in BankSOC Lab are **manual and approval-based**.

## Workflow

1. **Triage:** Confirm alert ID, UTC timestamp, rule rationale, source/destination IPs, and host criticality.
2. **Scope & Pivot:**
   - Check `nftables` logs (`BANKSOC-DROP:` / `BANKSOC-ALLOW:`) for policy enforcement.
   - Pivot to Zeek `conn.log` / `http.log` / `dns.log` and Suricata `eve.json` for flow context.
   - Inspect endpoint `auth.log` and `audit.log` on `corp-linux` for process/user attribution.
   - Extract PCAP slice with `./scripts/capture-pcap.sh` or `tshark`.
3. **Contain (Manual Approval Required):** Document proposed containment (e.g., temporary IP block or account lock) in `incident_record.yaml` with `approved_by: null` until an authorized operator approves.
4. **Evidence & Closure:** Run `./scripts/export-evidence.sh <SCENARIO>` to generate SHA-256 manifests and populate `incident_record.yaml`.
5. **Lessons Learned:** Record tuning opportunities, false positives, and blind spots.
