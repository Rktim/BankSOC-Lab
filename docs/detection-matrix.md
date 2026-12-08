# BankSOC Lab — Detection Matrix

| Scenario | MITRE ATT&CK | Data Sources | Suricata SID | Wazuh Rule ID | Positive Test | Negative Test | Known Blind Spots |
|---|---|---|---|---|---|---|---|
| `LAB-01` Port Scan | `T1046`, `T1595.002` | `nftables`, Suricata, Zeek, `tshark` | `9000101`, `9000102` | `100101`, `100102`, `100501` | `nmap -sS --top-ports 100` | Single `curl /health` | Very slow scans below 15 SYNs / 10s threshold |
| `LAB-02` SSH Failures | `T1110.001` | `sshd` (`auth.log`), Wazuh | `9000201` | `100200`, `100201` | 6 failed SSH logins in 60s | 1 failed SSH login | Distributed low-and-slow spraying (<5 per 60s per IP) |
| `LAB-03` Internal Conn | `T1021`, `T1046`, `T1190` | `nftables`, Suricata, Zeek, `tshark` | `9000301`, `9000302` | `100101`, `100300` | `corp-linux` -> `10.10.10.10:80` | `corp-linux` -> `10.30.10.10:1514` | Traffic within the same Docker bridge not traversing `firewall` |
| `LAB-04` Linux FIM/Audit | `T1565.001`, `T1098`, `T1059.004` | Wazuh `syscheck`, `auditd`, `syslog` | N/A (endpoint) | `100400`, `100401` | Write `/etc/banksoc/lab_policy.conf` | `touch /tmp/benign.txt` | Containerized `auditd` requires `AUDIT_CONTROL` & host kernel support |
