# LAB-04: Expected Telemetry & Investigation Queries

## 1. Wazuh FIM (`syscheck`)
- Rule `100400` (level 10): File created/modified in `/etc/banksoc/lab_policy.conf`
- Fields: `syscheck.path`, `syscheck.event` (`added` / `modified`), `syscheck.sha256_after`, `agent.ip` (`10.20.10.30`)

## 2. Linux `auditd` (`/var/log/audit/audit.log`)
- Key `banksoc_fim_config`: `SYSCALL` / `PATH` record for `/etc/banksoc/lab_policy.conf`
- Key `banksoc_exec`: `EXECVE` record with `uid`, `auid`, `comm`, `exe`
- Wazuh Rule `100401` (level 9, MITRE `T1059.004`)

## 3. Linux `syslog` / `journald`
- Tag `banksoc-lab04`: `LAB-04 synthetic FIM and command execution test executed`
