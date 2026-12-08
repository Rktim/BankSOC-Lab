# LAB-02: Repeated Failed SSH Authentication to Corporate Linux Endpoint

## Hypothesis

When 6 consecutive failed SSH login attempts are made against `corp-linux` (`10.20.10.30`) for synthetic user `labuser` (or `invaliduser`):

1. `sshd` logs `Failed password` / `Invalid user` events to `/var/log/auth.log` (and `journald` / `rsyslog`), forwarded to Wazuh (`10.30.10.10:514`).
2. Wazuh rule `100200` matches each individual SSH authentication failure.
3. Once 5+ failures occur from the same source IP within 60 seconds, Wazuh correlation rule `100201` (MITRE `T1110.001`) fires with severity level `10`.
4. Note on segmentation: `wan_sim` (`10.0.0.10`) is blocked from reaching `corp` by `nftables`. Therefore, `LAB-02` executes the SSH attempts from `sensor` (`10.30.10.20`, which is permitted to SSH-manage `corp` by policy) or locally on `corp-linux` to test endpoint `sshd` + Wazuh correlation independently of firewall blocks.

## Safety Boundary

- Uses synthetic account `labuser` with an intentionally wrong password (`WrongLabPass!`).
- Target is strictly `10.20.10.30` (`banksoc-corp-linux`).
