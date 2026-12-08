# LAB-01: Authorized Nmap Port & Service Scan against DMZ

## Hypothesis

When the `attacker` host (`10.0.0.10` in `wan_sim`) performs an authorized TCP SYN and service-version Nmap scan against `dmz-web` (`10.10.10.10` in `dmz`):

1. The `nftables` firewall (`10.0.0.1` -> `10.10.10.1`) will **permit** ports `80` and `443` (`BANKSOC-ALLOW: wan-to-dmz-http`) and **drop + log** all other scanned ports (`BANKSOC-DROP: forward`).
2. Suricata on `sensor` will trigger SID `9000101` (`BANKSOC LAB-01 Nmap TCP SYN Port Scan against DMZ`) and, if HTTP NSE/version probing is used, SID `9000102`.
3. Zeek will record rejected/incomplete connections in `conn.log` (`S0` / `REJ`) and HTTP probes in `http.log`.
4. Wazuh will correlate the Suricata EVE JSON alert (rule `100501`) and repeated `nftables` drops (rule `100102`).

## Safety Boundary

- Target is strictly `10.10.10.10` (`banksoc-dmz-web`) inside the isolated `dmz` Docker network (`internal: true`).
- No external or host-LAN targets are touched.
