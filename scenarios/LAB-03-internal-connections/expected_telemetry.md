# LAB-03: Expected Telemetry & Investigation Queries

## 1. Firewall (`nftables`)
- Corp -> DMZ: `BANKSOC-DROP: forward ... SRC=10.20.10.30 DST=10.10.10.10 PROTO=TCP ... DPT=80`
- WAN-SIM -> Corp: `BANKSOC-DROP: wan-to-internal ... SRC=10.0.0.10 DST=10.20.10.30 PROTO=TCP ... DPT=22`

## 2. Suricata (`eve.json`)
- SID `9000301`: `BANKSOC LAB-03 Unexpected Corporate to DMZ TCP Connection`
- SID `9000302`: `BANKSOC LAB-03 Blocked WAN-SIM to Internal Zone Traffic`

## 3. Zeek (`conn.log`)
- `id.orig_h: "10.20.10.30"`, `id.resp_h: "10.10.10.10"`, `id.resp_p: 80`, `conn_state: "S0"`

## 4. Wazuh Alerts
- Rule `100101` (Inter-zone packet dropped)
- Rule `100300` (Blocked unexpected Corporate-to-DMZ connection, MITRE `T1021` / `T1046`)

## 5. `tshark` / Wireshark Filter
```text
(ip.src == 10.20.10.30 && ip.dst == 10.10.10.10) || (ip.src == 10.0.0.10 && ip.dst == 10.20.10.30)
```
