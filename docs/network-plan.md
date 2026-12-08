# BankSOC Lab — Network Plan

## Zones & Subnets

All Docker networks use `internal: true` so no lab container has a direct route to the host LAN or public internet.

| Zone | Network Name | Subnet | Gateway | Assigned Hosts |
|---|---|---|---|---|
| WAN-SIM | `wan_sim` | `10.0.0.0/24` | `10.0.0.254` | `firewall` (`10.0.0.1`), `attacker` (`10.0.0.10`) |
| DMZ | `dmz` | `10.10.10.0/24` | `10.10.10.254` | `firewall` (`10.10.10.1`), `dmz-web` (`10.10.10.10`), `sensor` (`10.10.10.250`) |
| Corporate | `corp` | `10.20.10.0/24` | `10.20.10.254` | `firewall` (`10.20.10.1`), `corp-linux` (`10.20.10.30`), `sensor` (`10.20.10.250`) |
| SOC / Mgmt | `soc_mgmt` | `10.30.10.0/24` | `10.30.10.254` | `firewall` (`10.30.10.1`), `wazuh` (`10.30.10.10`), `wazuh-indexer` (`10.30.10.11`), `wazuh-dashboard` (`10.30.10.12`), `sensor` (`10.30.10.20`) |

## Inter-Zone Firewall Policy (`infra/firewall/nftables.conf`)

- **Default policy:** `drop` on `input` and `forward` chains.
- **WAN-SIM -> DMZ:** Only `tcp/80` and `tcp/443` to `10.10.10.10` (`BANKSOC-ALLOW: wan-to-dmz-http`).
- **WAN-SIM -> Corp / SOC:** Explicitly dropped and logged (`BANKSOC-DROP: wan-to-internal`).
- **Corp / DMZ -> SOC:** Only Wazuh (`tcp/1514`, `tcp/1515`) and syslog (`tcp/514`, `udp/514`) to `10.30.10.10`.
- **SOC -> DMZ / Corp:** Management (`tcp/22`, `tcp/80`, `tcp/443`, `icmp`) from `10.30.10.0/24`.
- **Corp -> DMZ:** Denied by default-deny `forward` chain (`BANKSOC-DROP: forward`).
