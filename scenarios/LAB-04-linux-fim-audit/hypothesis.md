# LAB-04: File Integrity Change & Suspicious Command Execution on Linux Endpoint

## Hypothesis

When a synthetic sensitive configuration file is created/modified in `/etc/banksoc/lab_policy.conf` and a flagged command is executed on `corp-linux` (`10.20.10.30`):

1. Wazuh File Integrity Monitoring (`syscheck`) detects the create/modify/delete event in `/etc/banksoc/` and triggers custom rule `100400` (MITRE `T1565.001` / `T1098`).
2. Linux `auditd` (`banksoc.rules`) logs the write syscall (`-w /etc/banksoc/ -p wa -k banksoc_fim_config`) and command execution (`-S execve -k banksoc_exec`) to `/var/log/audit/audit.log`.
3. Wazuh rule `100401` alerts on `auditd` events matching `banksoc_exec`, `banksoc_identity`, `banksoc_fim_config`, or `banksoc_priv_esc` (MITRE `T1059.004`).

## Safety Boundary

- Modifies only synthetic file `/etc/banksoc/lab_policy.conf` inside `banksoc-corp-linux` and cleans up or leaves a harmless marker.
- Does not modify real system binaries or host files.
