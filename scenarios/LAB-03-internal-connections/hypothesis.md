# LAB-03: Unexpected Corporate-to-DMZ or Blocked Zone Connection

## Hypothesis

When `corp-linux` (`10.20.10.30` in `corp`) initiates an unexpected connection to `dmz-web` (`10.10.10.10:80` or `:443`), OR when `attacker` (`10.0.0.10` in `wan_sim`) attempts to connect directly to `corp-linux` (`10.20.10.30:22`):

1. The `nftables` firewall **drops and logs** both connections (`BANKSOC-DROP: forward` and `BANKSOC-DROP: wan-to-internal`).
2. Suricata triggers SID `9000301` (`BANKSOC LAB-03 Unexpected Corporate to DMZ TCP Connection`) and/or SID `9000302` (`BANKSOC LAB-03 Blocked WAN-SIM to Internal Zone Traffic`).
3. Zeek logs the attempted connection in `conn.log` with `conn_state: "S0"`.
4. Wazuh correlates the `nftables` drop via rule `100101` and `100300` (Corporate-to-DMZ policy violation, MITRE `T1021` / `T1046`).

## Safety Boundary

- Only connects between `10.20.10.30`, `10.10.10.10`, and `10.0.0.10` inside the isolated Docker Compose networks.
